import Foundation
import UIKit

struct EstimateResult: Identifiable, Hashable {
    let id: UUID
    var foodName: String
    var confidence: Double
    var portionGrams: Double
    var macros: MacroTotals
    var matchedFoodID: String?
    var notes: String
    var source: EstimateSource
    var imageData: Data?

    enum EstimateSource: String, Hashable {
        case visionMatch
        case heuristicFallback
        case manual
    }

    init(
        id: UUID = UUID(),
        foodName: String,
        confidence: Double,
        portionGrams: Double,
        macros: MacroTotals,
        matchedFoodID: String? = nil,
        notes: String,
        source: EstimateSource,
        imageData: Data? = nil
    ) {
        self.id = id
        self.foodName = foodName
        self.confidence = confidence
        self.portionGrams = portionGrams
        self.macros = macros
        self.matchedFoodID = matchedFoodID
        self.notes = notes
        self.source = source
        self.imageData = imageData
    }

    var confidenceLabel: String {
        switch confidence {
        case 0.7...: return "Likely match"
        case 0.4..<0.7: return "Rough estimate"
        default: return "Low confidence — edit before saving"
        }
    }
}
