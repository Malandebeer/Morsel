import SwiftUI
import SwiftData

struct EstimateReviewView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State var estimate: EstimateResult
    @State private var saveError: String?
    @State private var didSave = false

    var body: some View {
        NavigationStack {
            ZStack {
                AtmosphericBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        if let data = estimate.imageData, let image = UIImage(data: data) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 220)
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        }

                        Text(estimate.confidenceLabel)
                            .font(MorselTheme.caption)
                            .foregroundStyle(MorselTheme.leaf)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(MorselTheme.leaf.opacity(0.15), in: Capsule())

                        TextField("Food name", text: $estimate.foodName)
                            .font(MorselTheme.title)
                            .foregroundStyle(MorselTheme.parchment)
                            .textFieldStyle(.plain)

                        Text(estimate.notes)
                            .font(MorselTheme.body)
                            .foregroundStyle(MorselTheme.stone)

                        VStack(alignment: .leading, spacing: 12) {
                            stepperRow("Portion", value: $estimate.portionGrams, step: 10, unit: "g") {
                                rescaleFromPortion()
                            }
                            macroField("Calories", value: binding(\.calories))
                            macroField("Protein", value: binding(\.protein), unit: "g")
                            macroField("Carbs", value: binding(\.carbs), unit: "g")
                            macroField("Fat", value: binding(\.fat), unit: "g")
                        }
                        .padding(18)
                        .background(MorselTheme.parchment.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                        Button {
                            save()
                        } label: {
                            Text(app.purchases.isUnlocked ? "Save to today" : "Unlock to save")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(MorselPrimaryButtonStyle())

                        if let saveError {
                            Text(saveError)
                                .font(MorselTheme.caption)
                                .foregroundStyle(MorselTheme.fig)
                        }
                    }
                    .morselScreenPadding()
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Review estimate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(MorselTheme.parchment)
                }
            }
            .alert("Saved", isPresented: $didSave) {
                Button("OK") {
                    dismiss()
                    app.selectedTab = .today
                    app.pendingEstimate = nil
                }
            } message: {
                Text("Added to today’s log.")
            }
        }
    }

    private func binding(_ keyPath: WritableKeyPath<MacroTotals, Double>) -> Binding<Double> {
        Binding(
            get: { estimate.macros[keyPath: keyPath] },
            set: { estimate.macros[keyPath: keyPath] = $0 }
        )
    }

    private func rescaleFromPortion() {
        guard let id = estimate.matchedFoodID,
              let food = app.nutrition.food(id: id) else { return }
        estimate.macros = food.scaled(toGrams: estimate.portionGrams)
    }

    private func save() {
        guard app.purchases.isUnlocked else {
            app.showPaywall = true
            return
        }
        do {
            try app.meals.save(estimate: estimate, context: modelContext)
            didSave = true
        } catch {
            saveError = error.localizedDescription
        }
    }

    @ViewBuilder
    private func macroField(_ title: String, value: Binding<Double>, unit: String = "kcal") -> some View {
        HStack {
            Text(title)
                .foregroundStyle(MorselTheme.stone)
            Spacer()
            TextField(title, value: value, format: .number.precision(.fractionLength(0)))
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(MorselTheme.parchment)
                .frame(width: 80)
            Text(unit)
                .foregroundStyle(MorselTheme.stone)
                .frame(width: 36, alignment: .leading)
        }
        .font(MorselTheme.body)
    }

    private func stepperRow(
        _ title: String,
        value: Binding<Double>,
        step: Double,
        unit: String,
        onChange: @escaping () -> Void
    ) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(MorselTheme.stone)
            Spacer()
            Button {
                value.wrappedValue = max(10, value.wrappedValue - step)
                onChange()
            } label: {
                Image(systemName: "minus.circle.fill")
            }
            Text("\(Int(value.wrappedValue))\(unit)")
                .foregroundStyle(MorselTheme.parchment)
                .frame(minWidth: 64)
            Button {
                value.wrappedValue += step
                onChange()
            } label: {
                Image(systemName: "plus.circle.fill")
            }
        }
        .font(MorselTheme.body)
        .foregroundStyle(MorselTheme.leaf)
    }
}
