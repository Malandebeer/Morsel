import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class AppModel {
    let meals = MealStore()
    let nutrition = NutritionDatabase()
    let estimator = FoodEstimateService()
    let purchases = PurchaseManager()
    let auth = AuthManager()

    var selectedTab: AppTab = .today
    var showPaywall = false
    var pendingEstimate: EstimateResult?
    var captureImage: UIImage?

    func bootstrap() async {
        nutrition.loadIfNeeded()
        await purchases.load()
        await auth.refresh()
        await meals.refreshFromCloudIfPossible()
    }

    #if DEBUG
    /// Marks lifetime unlock so Simulator demos can save without StoreKit friction.
    func ensureDemoUnlockIfNeeded() {
        if !purchases.isUnlocked {
            purchases.unlockForDemo()
        }
    }
    #endif
}

enum AppTab: Hashable {
    case today
    case history
    case capture
    case goals
    case account
}
