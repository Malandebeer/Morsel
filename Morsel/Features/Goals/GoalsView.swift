import SwiftUI

struct GoalsView: View {
    @Environment(AppModel.self) private var app
    @State private var goals: MacroGoals = .default
    @State private var savedFlash = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Goals")
                        .font(.system(size: 40, weight: .semibold, design: .serif))
                        .foregroundStyle(MorselTheme.parchment)
                        .padding(.top, 12)

                    Text("Set daily targets. Morsel keeps them on device and syncs with your Apple ID when iCloud is on.")
                        .font(MorselTheme.body)
                        .foregroundStyle(MorselTheme.stone)

                    goalSlider("Calories", value: $goals.calories, range: 1200...4000, step: 50, unit: "kcal", tint: MorselTheme.fig)
                    goalSlider("Protein", value: $goals.protein, range: 40...250, step: 5, unit: "g", tint: MorselTheme.leaf)
                    goalSlider("Carbs", value: $goals.carbs, range: 50...400, step: 5, unit: "g", tint: Color(red: 0.78, green: 0.68, blue: 0.38))
                    goalSlider("Fat", value: $goals.fat, range: 20...150, step: 5, unit: "g", tint: MorselTheme.moss)

                    Button {
                        app.meals.goals = goals
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                            savedFlash = true
                        }
                        Task {
                            try? await Task.sleep(for: .seconds(1.2))
                            savedFlash = false
                        }
                    } label: {
                        Text(savedFlash ? "Saved" : "Save goals")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MorselPrimaryButtonStyle())
                }
                .morselScreenPadding()
                .padding(.bottom, 28)
            }
            .navigationBarHidden(true)
            .onAppear { goals = app.meals.goals }
        }
    }

    private func goalSlider(
        _ title: String,
        value: Binding<Int>,
        range: ClosedRange<Int>,
        step: Int,
        unit: String,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(MorselTheme.parchment)
                Spacer()
                Text("\(value.wrappedValue) \(unit)")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(tint)
                    .contentTransition(.numericText())
            }
            Slider(
                value: Binding(
                    get: { Double(value.wrappedValue) },
                    set: { value.wrappedValue = Int($0) }
                ),
                in: Double(range.lowerBound)...Double(range.upperBound),
                step: Double(step)
            )
            .tint(tint)
        }
        .padding(16)
        .background(MorselTheme.parchment.opacity(0.05), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
