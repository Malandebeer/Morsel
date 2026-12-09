import Foundation

struct FoodItem: Codable, Identifiable, Hashable, Sendable {
    var id: String
    var name: String
    var brand: String?
    var keywords: [String]
    var servingGrams: Double
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var fiber: Double?

    func scaled(toGrams grams: Double) -> MacroTotals {
        let factor = grams / max(servingGrams, 1)
        return MacroTotals(
            calories: calories * factor,
            protein: protein * factor,
            carbs: carbs * factor,
            fat: fat * factor
        )
    }
}

struct MacroTotals: Codable, Hashable, Sendable {
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    static let zero = MacroTotals(calories: 0, protein: 0, carbs: 0, fat: 0)

    static func + (lhs: MacroTotals, rhs: MacroTotals) -> MacroTotals {
        MacroTotals(
            calories: lhs.calories + rhs.calories,
            protein: lhs.protein + rhs.protein,
            carbs: lhs.carbs + rhs.carbs,
            fat: lhs.fat + rhs.fat
        )
    }

    var calorieInt: Int { Int(calories.rounded()) }
    var proteinInt: Int { Int(protein.rounded()) }
    var carbsInt: Int { Int(carbs.rounded()) }
    var fatInt: Int { Int(fat.rounded()) }
}
