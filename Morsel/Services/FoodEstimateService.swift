import Foundation
import UIKit
import Vision

actor FoodEstimateService {
    func estimate(image: UIImage, database: NutritionDatabase) async -> EstimateResult {
        let imageData = image.jpegData(compressionQuality: 0.82)
        let labels = await classify(image: image)

        // NutritionDatabase is MainActor — hop carefully
        let match: (FoodItem, Double)? = await MainActor.run {
            database.loadIfNeeded()
            return database.bestMatch(forLabels: labels)
        }

        if let (food, score) = match {
            let portion = Self.heuristicPortion(for: food, image: image)
            let macros = food.scaled(toGrams: portion)
            return EstimateResult(
                foodName: food.name,
                confidence: score,
                portionGrams: portion,
                macros: macros,
                matchedFoodID: food.id,
                notes: "Matched on-device labels to the local nutrition library. Portion is a plate heuristic — adjust before saving.",
                source: .visionMatch,
                imageData: imageData
            )
        }

        // Graceful fallback: mixed plate estimate when Vision labels don't map cleanly
        let fallback = await MainActor.run { () -> FoodItem in
            database.loadIfNeeded()
            return database.food(id: "usda-plate") ?? NutritionDatabase.seedFoods.last!
        }
        let portion = Self.heuristicPortion(for: fallback, image: image)
        let topLabel = labels.first?.identifier.replacingOccurrences(of: "_", with: " ") ?? "meal"
        return EstimateResult(
            foodName: "Estimated \(topLabel)",
            confidence: 0.28,
            portionGrams: portion,
            macros: fallback.scaled(toGrams: portion),
            matchedFoodID: fallback.id,
            notes: "On-device classifier didn't confidently map to a food. Using a mixed-plate heuristic — edit name and macros.",
            source: .heuristicFallback,
            imageData: imageData
        )
    }

    private func classify(image: UIImage) async -> [(identifier: String, confidence: Double)] {
        guard let cgImage = image.cgImage else { return [] }

        return await withCheckedContinuation { continuation in
            let request = VNClassifyImageRequest { request, _ in
                let observations = (request.results as? [VNClassificationObservation]) ?? []
                let mapped = observations.prefix(12).map {
                    (identifier: $0.identifier, confidence: Double($0.confidence))
                }
                continuation.resume(returning: Array(mapped))
            }

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(returning: [])
            }
        }
    }

    /// Rough plate-fill heuristic from image brightness / aspect — honest, not magic.
    private static func heuristicPortion(for food: FoodItem, image: UIImage) -> Double {
        let base = food.servingGrams
        let areaFactor = min(max((image.size.width * image.size.height) / (1200 * 1200), 0.7), 1.6)
        // Prefer typical meal servings over single USDA serving when base is small
        let mealBias = base < 80 ? 2.2 : (base < 150 ? 1.4 : 1.0)
        return (base * mealBias * areaFactor).rounded()
    }
}
