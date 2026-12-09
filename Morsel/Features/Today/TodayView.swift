import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(AppModel.self) private var app
    @Query(sort: \MealLog.createdAt, order: .reverse) private var logs: [MealLog]
    @State private var pulseCapture = false

    private var today: [MealLog] {
        let start = Calendar.current.startOfDay(for: .now)
        return logs.filter { $0.createdAt >= start }
    }

    private var totals: MacroTotals {
        today.reduce(.zero) { $0 + $1.macros }
    }

    private var goals: MacroGoals { app.meals.goals }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    brandHeader
                    CalorieHero(calories: totals.calorieInt, goal: goals.calories)
                        .padding(.top, 4)

                    HStack(spacing: 16) {
                        MacroRing(
                            progress: Double(totals.proteinInt) / Double(max(goals.protein, 1)),
                            label: "Protein",
                            value: "\(totals.proteinInt)g",
                            tint: MorselTheme.leaf
                        )
                        MacroRing(
                            progress: Double(totals.carbsInt) / Double(max(goals.carbs, 1)),
                            label: "Carbs",
                            value: "\(totals.carbsInt)g",
                            tint: Color(red: 0.78, green: 0.68, blue: 0.38)
                        )
                        MacroRing(
                            progress: Double(totals.fatInt) / Double(max(goals.fat, 1)),
                            label: "Fat",
                            value: "\(totals.fatInt)g",
                            tint: MorselTheme.fig
                        )
                    }
                    .frame(maxWidth: .infinity)

                    snapCTA

                    VStack(alignment: .leading, spacing: 14) {
                        Text(today.isEmpty ? "Nothing logged yet" : "Today’s bites")
                            .font(MorselTheme.title)
                            .foregroundStyle(MorselTheme.parchment)

                        if today.isEmpty {
                            Text("Photograph a plate and Morsel will estimate macros on device.")
                                .font(MorselTheme.body)
                                .foregroundStyle(MorselTheme.stone)
                        } else {
                            ForEach(today, id: \.id) { log in
                                mealRow(log)
                            }
                        }
                    }
                }
                .morselScreenPadding()
                .padding(.bottom, 28)
            }
            .navigationBarHidden(true)
        }
    }

    private var brandHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Morsel")
                .font(.system(size: 48, weight: .semibold, design: .serif))
                .foregroundStyle(MorselTheme.parchment)
                .accessibilityAddTraits(.isHeader)

            Text(dateLabel)
                .font(MorselTheme.caption)
                .foregroundStyle(MorselTheme.stone)
                .textCase(.uppercase)
                .tracking(1.2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private var snapCTA: some View {
        Button {
            app.selectedTab = .capture
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "camera.fill")
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Snap a meal")
                        .font(.system(.headline, design: .rounded).weight(.semibold))
                    Text("On-device estimate · local nutrition DB")
                        .font(MorselTheme.caption)
                        .opacity(0.8)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .opacity(0.7)
            }
            .foregroundStyle(MorselTheme.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(MorselTheme.parchment)
                    .shadow(color: MorselTheme.glow, radius: pulseCapture ? 18 : 8, y: 4)
            )
            .scaleEffect(pulseCapture ? 1.015 : 1)
        }
        .buttonStyle(.plain)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                pulseCapture = true
            }
        }
    }

    private func mealRow(_ log: MealLog) -> some View {
        HStack(alignment: .center, spacing: 14) {
            if let data = log.imageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 54, height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(MorselTheme.moss.opacity(0.55))
                    .frame(width: 54, height: 54)
                    .overlay {
                        Image(systemName: "fork.knife")
                            .foregroundStyle(MorselTheme.parchment.opacity(0.8))
                    }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(log.title)
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(MorselTheme.parchment)
                Text("\(log.mealSlot) · \(Int(log.calories.rounded())) kcal")
                    .font(MorselTheme.caption)
                    .foregroundStyle(MorselTheme.stone)
            }
            Spacer()
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE · d MMM"
        return formatter.string(from: .now)
    }
}
