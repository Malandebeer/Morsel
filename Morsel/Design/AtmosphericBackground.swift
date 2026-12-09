import SwiftUI

struct AtmosphericBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drift = false

    var body: some View {
        ZStack {
            MorselTheme.ink

            // Warm dusk wash — food-native, not purple
            RadialGradient(
                colors: [
                    Color(red: 0.35, green: 0.28, blue: 0.12).opacity(0.55),
                    Color.clear
                ],
                center: .init(x: 0.15, y: 0.08),
                startRadius: 20,
                endRadius: 380
            )
            .scaleEffect(drift ? 1.08 : 1.0)
            .offset(x: drift ? 18 : 0, y: drift ? 10 : 0)

            RadialGradient(
                colors: [
                    MorselTheme.moss.opacity(0.45),
                    Color.clear
                ],
                center: .init(x: 0.85, y: 0.75),
                startRadius: 40,
                endRadius: 420
            )
            .scaleEffect(drift ? 1.0 : 1.1)

            // Soft grain veil
            LinearGradient(
                colors: [
                    MorselTheme.parchment.opacity(0.04),
                    Color.clear,
                    MorselTheme.leaf.opacity(0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                drift = true
            }
        }
    }
}
