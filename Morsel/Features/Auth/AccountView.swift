import AuthenticationServices
import SwiftUI

struct AccountView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Account")
                        .font(.system(size: 40, weight: .semibold, design: .serif))
                        .foregroundStyle(MorselTheme.parchment)
                        .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 10) {
                        Text(app.auth.isSignedIn ? (app.auth.displayName ?? "Signed in") : "Welcome")
                            .font(MorselTheme.title)
                            .foregroundStyle(MorselTheme.parchment)
                        Text(app.auth.statusMessage)
                            .font(MorselTheme.body)
                            .foregroundStyle(MorselTheme.stone)
                    }

                    if app.auth.isSignedIn {
                        Button("Sign out") {
                            app.auth.signOut()
                        }
                        .buttonStyle(MorselSecondaryButtonStyle())
                    } else {
                        SignInWithAppleButton(.signIn) { request in
                            request.requestedScopes = [.fullName, .email]
                        } onCompletion: { result in
                            app.auth.handleAuthorization(result)
                        }
                        .signInWithAppleButtonStyle(.white)
                        .frame(height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                        #if DEBUG
                        Button("Demo Sign in with Apple") {
                            app.auth.demoSignIn()
                        }
                        .buttonStyle(MorselSecondaryButtonStyle())
                        #endif
                    }

                    Divider().overlay(MorselTheme.parchment.opacity(0.12))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Unlock")
                            .font(MorselTheme.title)
                            .foregroundStyle(MorselTheme.parchment)
                        Text(app.purchases.isUnlocked ? "Lifetime unlock active" : "Morsel is locked — \(app.purchases.displayPrice) once")
                            .font(MorselTheme.body)
                            .foregroundStyle(MorselTheme.stone)

                        if !app.purchases.isUnlocked {
                            Button("View lifetime unlock") {
                                app.showPaywall = true
                            }
                            .buttonStyle(MorselPrimaryButtonStyle())
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Privacy")
                            .font(MorselTheme.title)
                            .foregroundStyle(MorselTheme.parchment)
                        Text("Meal photos are estimated on device. Logs sync through your private CloudKit database when signed in — no cloud vision API.")
                            .font(MorselTheme.body)
                            .foregroundStyle(MorselTheme.stone)
                        Text(app.meals.cloudStatusMessage)
                            .font(MorselTheme.caption)
                            .foregroundStyle(MorselTheme.stone.opacity(0.85))
                    }
                }
                .morselScreenPadding()
                .padding(.bottom, 28)
            }
            .navigationBarHidden(true)
        }
    }
}
