import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MealLog.createdAt, order: .reverse) private var logs: [MealLog]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Log")
                        .font(.system(size: 40, weight: .semibold, design: .serif))
                        .foregroundStyle(MorselTheme.parchment)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 12, leading: 22, bottom: 8, trailing: 22))

                    weekStrip
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 22, bottom: 12, trailing: 22))
                }

                if logs.isEmpty {
                    Section {
                        Text("Your meal history will gather here.")
                            .font(MorselTheme.body)
                            .foregroundStyle(MorselTheme.stone)
                            .listRowBackground(Color.clear)
                    }
                } else {
                    ForEach(groupedKeys, id: \.self) { day in
                        Section(dayTitle(day)) {
                            ForEach(grouped[day] ?? [], id: \.id) { log in
                                historyRow(log)
                                    .listRowBackground(MorselTheme.parchment.opacity(0.04))
                                    .swipeActions {
                                        Button(role: .destructive) {
                                            try? app.meals.delete(log, context: modelContext)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                    }
                }

                Section {
                    Text(app.meals.cloudStatusMessage)
                        .font(MorselTheme.caption)
                        .foregroundStyle(MorselTheme.stone.opacity(0.8))
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .navigationBarHidden(true)
        }
    }

    private var grouped: [Date: [MealLog]] {
        Dictionary(grouping: logs) { Calendar.current.startOfDay(for: $0.createdAt) }
    }

    private var groupedKeys: [Date] {
        grouped.keys.sorted(by: >)
    }

    private var weekStrip: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let days = (0..<7).compactMap { calendar.date(byAdding: .day, value: -6 + $0, to: today) }

        return HStack(alignment: .bottom, spacing: 8) {
            ForEach(days, id: \.self) { day in
                let total = logs
                    .filter { calendar.isDate($0.createdAt, inSameDayAs: day) }
                    .reduce(0.0) { $0 + $1.calories }
                let height = max(10, min(72, total / 30))

                VStack(spacing: 6) {
                    Capsule()
                        .fill(
                            calendar.isDateInToday(day)
                            ? AnyShapeStyle(LinearGradient(colors: [MorselTheme.fig, MorselTheme.leaf], startPoint: .bottom, endPoint: .top))
                            : AnyShapeStyle(MorselTheme.parchment.opacity(0.18))
                        )
                        .frame(width: 18, height: height)
                    Text(shortDay(day))
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(MorselTheme.stone)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 12)
        .accessibilityLabel("Weekly calorie bars")
    }

    private func historyRow(_ log: MealLog) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text(log.title)
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(MorselTheme.parchment)
                Text("\(log.mealSlot) · P \(Int(log.protein))  C \(Int(log.carbs))  F \(Int(log.fat))")
                    .font(MorselTheme.caption)
                    .foregroundStyle(MorselTheme.stone)
            }
            Spacer()
            Text("\(Int(log.calories))")
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(MorselTheme.parchment)
            Text("kcal")
                .font(MorselTheme.caption)
                .foregroundStyle(MorselTheme.stone)
        }
        .padding(.vertical, 8)
    }

    private func dayTitle(_ day: Date) -> String {
        if Calendar.current.isDateInToday(day) { return "Today" }
        if Calendar.current.isDateInYesterday(day) { return "Yesterday" }
        let f = DateFormatter()
        f.dateFormat = "EEEE d MMM"
        return f.string(from: day)
    }

    private func shortDay(_ day: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEEE"
        return f.string(from: day)
    }
}
