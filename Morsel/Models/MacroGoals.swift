import Foundation

struct MacroGoals: Codable, Hashable, Sendable {
    var calories: Int
    var protein: Int
    var carbs: Int
    var fat: Int

    static let `default` = MacroGoals(calories: 2200, protein: 140, carbs: 220, fat: 70)
}
