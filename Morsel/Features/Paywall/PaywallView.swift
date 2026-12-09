import SwiftUI

struct PaywallView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var appear = false

    var body: some View {
        ZStack {
            AtmosphericBackground()

            VStack(spacing: 28) {
                Capsule()
                    .fill(MorselTheme.parchment.opacity(0.25))
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)

                Spacer(minLength: 8)

                VStack(spacing: 10) {
                    Text("Morsel")
                        .font(.system(size: 44, weight: .semibold, design: .serif))
                        .foregroundStyle(MorselTheme.parchment)

                    Text("One price. Forever.")
                        .font(.system(.title2, design: .rounded).weight(.semibold))
                        .foregroundStyle(MorselTheme.parchment)
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 8)

                    Text("Pay once for unlimited on-device meal estimates, history, and iCloud sync. Not a subscription.")
                        .font(MorselTheme.body)
                        .foregroundStyle(MorselTheme.stone)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }

                VStack(spacing: 6) {
                    Text(app.purchases.displayPrice)
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(MorselTheme.parchment)
                    Text("Lifetime unlock")
                        .font(MorselTheme.caption)
                        .foregroundStyle(MorselTheme.leaf)
                        .textCase(.uppercase)
                        .tracking(1.4)
                }
                .padding(.vertical, 22)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(MorselTheme.parchment.opacity(0.18), lineWidth: 1)
                        .background(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(MorselTheme.parchment.opacity(0.05))
                        )
                )
                .scaleEffect(appear ? 1 : 0.96)

                VStack(alignment: .leading, spacing: 12) {
                    feature("Photo → on-device estimate")
                    feature("Local USDA-style nutrition library")
                    feature("Sign in with Apple + CloudKit sync")
                    feature("No recurring fees, ever")
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    Task {
                        await app.purchases.purchase()
                        if app.purchases.isUnlocked { dismiss() }
                    }
                } label: {
                    Text(app.purchases.isLoading ? "Loading…" : "Unlock forever")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(MorselPrimaryButtonStyle())
                .disabled(app.purchases.isLoading)

                Button("Restore purchase") {
                    Task { await app.purchases.restore() }
                }
                .font(MorselTheme.body)
                .foregroundStyle(MorselTheme.stone)

                #if DEBUG
                Button("Simulator unlock") {
                    app.purchases.unlockForDemo()
                    dismiss()
                }
                .font(MorselTheme.caption)
                .foregroundStyle(MorselTheme.leaf)
                #endif

                if let error = app.purchases.lastError {
                    Text(error)
                        .font(MorselTheme.caption)
                        .foregroundStyle(MorselTheme.fig)
                        .multilineTextAlignment(.center)
                }

                Spacer()
            }
            .morselScreenPadding()
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.84)) {
                appear = true
            }
        }
    }

    private func feature(_ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(MorselTheme.leaf)
            Text(text)
                .font(MorselTheme.body)
                .foregroundStyle(MorselTheme.parchment)
        }
    }
}
