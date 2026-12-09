import AuthenticationServices
import Foundation
import SwiftUI

@Observable
@MainActor
final class AuthManager: NSObject {
    private(set) var isSignedIn = false
    private(set) var userIdentifier: String?
    private(set) var displayName: String?
    private(set) var statusMessage: String = "Sign in with Apple to sync via iCloud"

    func refresh() async {
        guard let userID = UserDefaults.standard.string(forKey: "morsel.appleUserID") else {
            isSignedIn = false
            return
        }
        userIdentifier = userID
        displayName = UserDefaults.standard.string(forKey: "morsel.appleName")
        let provider = ASAuthorizationAppleIDProvider()
        do {
            let credentialState = try await provider.credentialState(forUserID: userID)
            switch credentialState {
            case .authorized:
                isSignedIn = true
                statusMessage = "Signed in with Apple"
            case .revoked, .notFound:
                signOut()
            default:
                isSignedIn = true
                statusMessage = "Apple ID session pending"
            }
        } catch {
            // Simulator often can't fully validate — keep cached session
            isSignedIn = true
            statusMessage = "Signed in (cached)"
        }
    }

    func handleAuthorization(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else { return }
            userIdentifier = credential.user
            UserDefaults.standard.set(credential.user, forKey: "morsel.appleUserID")
            if let fullName = credential.fullName {
                let name = PersonNameComponentsFormatter().string(from: fullName)
                if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                    displayName = name
                    UserDefaults.standard.set(name, forKey: "morsel.appleName")
                }
            }
            isSignedIn = true
            statusMessage = "Signed in with Apple"
        case .failure(let error):
            statusMessage = error.localizedDescription
        }
    }

    func signOut() {
        isSignedIn = false
        userIdentifier = nil
        displayName = nil
        UserDefaults.standard.removeObject(forKey: "morsel.appleUserID")
        UserDefaults.standard.removeObject(forKey: "morsel.appleName")
        statusMessage = "Signed out"
    }

    /// Simulator-friendly demo sign-in when Apple sheet isn't available.
    func demoSignIn() {
        userIdentifier = "demo.user.morsel"
        displayName = "Malan"
        UserDefaults.standard.set(userIdentifier, forKey: "morsel.appleUserID")
        UserDefaults.standard.set(displayName, forKey: "morsel.appleName")
        isSignedIn = true
        statusMessage = "Demo Apple session"
    }
}
