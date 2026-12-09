import Foundation
import SwiftData

@Model
final class MealLog {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var title: String = ""
    var calories: Double = 0
    var protein: Double = 0
    var carbs: Double = 0
    var fat: Double = 0
    var portionGrams: Double = 0
    var confidence: Double = 0
    var notes: String = ""
    var foodID: String?
    var imageData: Data?
    var cloudRecordName: String?
    var needsCloudSync: Bool = true

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        title: String,
        calories: Double,
        protein: Double,
        carbs: Double,
        fat: Double,
        portionGrams: Double,
        confidence: Double,
        notes: String = "",
        foodID: String? = nil,
        imageData: Data? = nil,
        cloudRecordName: String? = nil,
        needsCloudSync: Bool = true
    ) {
        self.id = id
        self.createdAt = createdAt
        self.title = title
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.portionGrams = portionGrams
        self.confidence = confidence
        self.notes = notes
        self.foodID = foodID
        self.imageData = imageData
        self.cloudRecordName = cloudRecordName
        self.needsCloudSync = needsCloudSync
    }

    var macros: MacroTotals {
        MacroTotals(calories: calories, protein: protein, carbs: carbs, fat: fat)
    }

    var mealSlot: String {
        let hour = Calendar.current.component(.hour, from: createdAt)
        switch hour {
        case 5..<11: return "Breakfast"
        case 11..<15: return "Lunch"
        case 15..<17: return "Snack"
        case 17..<22: return "Dinner"
        default: return "Late bite"
        }
    }
}
