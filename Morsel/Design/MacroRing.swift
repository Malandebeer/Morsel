import SwiftUI

struct MacroRing: View {
    let progress: Double
    let label: String
    let value: String
    let tint: Color
    var lineWidth: CGFloat = 10

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animated = 0.0

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .stroke(tint.opacity(0.18), lineWidth: lineWidth)

                Circle()
                    .trim(from: 0, to: min(max(animated, 0), 1))
                    .stroke(
                        AngularGradient(
                            colors: [tint.opacity(0.55), tint],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text(value)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(MorselTheme.parchment)
                    Text(label)
                        .font(MorselTheme.caption)
                        .foregroundStyle(MorselTheme.stone)
                }
            }
            .frame(width: 88, height: 88)
        }
        .onAppear {
            let target = min(max(progress, 0), 1.25)
            if reduceMotion {
                animated = min(target, 1)
            } else {
                withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) {
                    animated = min(target, 1)
                }
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.45)) {
                animated = min(max(newValue, 0), 1)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label) \(value)")
    }
}

struct CalorieHero: View {
    let calories: Int
    let goal: Int

    private var progress: Double {
        guard goal > 0 else { return 0 }
        return Double(calories) / Double(goal)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(calories)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(MorselTheme.parchment)
                    .contentTransition(.numericText())
                Text("/ \(goal) kcal")
                    .font(.system(.title3, design: .rounded).weight(.medium))
                    .foregroundStyle(MorselTheme.stone)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(MorselTheme.parchment.opacity(0.12))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [MorselTheme.fig.opacity(0.85), MorselTheme.leaf],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * min(progress, 1))
                }
            }
            .frame(height: 8)
        }
    }
}
