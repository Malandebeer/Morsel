import Foundation
import StoreKit

@Observable
@MainActor
final class PurchaseManager {
    static let productID = "com.watermelonweb.morsel.unlock"

    private(set) var product: Product?
    private(set) var isUnlocked = false
    private(set) var isLoading = false
    private(set) var lastError: String?
    @ObservationIgnored private var updatesTask: Task<Void, Never>?

    init() {
        // Simulator / StoreKit config convenience: allow unlock persistence
        isUnlocked = UserDefaults.standard.bool(forKey: "morsel.unlocked")
        updatesTask = Task { [weak self] in
            await self?.listenForTransactions()
        }
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let products = try await Product.products(for: [Self.productID])
            product = products.first
            await refreshEntitlements()
        } catch {
            lastError = "Store unavailable — you can still preview the app."
            // Keep local unlock flag for demo continuity
            isUnlocked = UserDefaults.standard.bool(forKey: "morsel.unlocked")
        }
    }

    func purchase() async {
        guard let product else {
            // Demo fallback when StoreKit config isn't attached yet
            isUnlocked = true
            UserDefaults.standard.set(true, forKey: "morsel.unlocked")
            lastError = nil
            return
        }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                isUnlocked = true
                UserDefaults.standard.set(true, forKey: "morsel.unlocked")
                await transaction.finish()
            case .userCancelled:
                break
            case .pending:
                lastError = "Purchase pending approval."
            @unknown default:
                break
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if !isUnlocked {
                lastError = "No prior unlock found for this Apple ID."
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    /// Debug / Simulator helper so demos aren't blocked.
    func unlockForDemo() {
        isUnlocked = true
        UserDefaults.standard.set(true, forKey: "morsel.unlocked")
    }

    private func refreshEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result),
               transaction.productID == Self.productID {
                isUnlocked = true
                UserDefaults.standard.set(true, forKey: "morsel.unlocked")
                return
            }
        }
    }

    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if let transaction = try? checkVerified(result),
               transaction.productID == Self.productID {
                isUnlocked = true
                UserDefaults.standard.set(true, forKey: "morsel.unlocked")
                await transaction.finish()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }

    var displayPrice: String {
        product?.displayPrice ?? "$5.00"
    }
}
