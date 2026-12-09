import Foundation
import Observation
import SwiftData
import UIKit

@Observable
@MainActor
final class MealStore {
    private let cloud = CloudKitMealRepository()
    private(set) var cloudStatusMessage: String = "Local only until iCloud is available"

    var goals: MacroGoals {
        get {
            if let data = UserDefaults.standard.data(forKey: "morsel.goals"),
               let decoded = try? JSONDecoder().decode(MacroGoals.self, from: data) {
                return decoded
            }
            return .default
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: "morsel.goals")
            }
        }
    }

    func todayTotals(from logs: [MealLog]) -> MacroTotals {
        let start = Calendar.current.startOfDay(for: .now)
        return logs
            .filter { $0.createdAt >= start }
            .reduce(.zero) { $0 + $1.macros }
    }

    func save(estimate: EstimateResult, context: ModelContext) throws {
        let log = MealLog(
            title: estimate.foodName,
            calories: estimate.macros.calories,
            protein: estimate.macros.protein,
            carbs: estimate.macros.carbs,
            fat: estimate.macros.fat,
            portionGrams: estimate.portionGrams,
            confidence: estimate.confidence,
            notes: estimate.notes,
            foodID: estimate.matchedFoodID,
            imageData: estimate.imageData,
            needsCloudSync: true
        )
        context.insert(log)
        try context.save()
        Task { await pushPending(context: context) }
    }

    func delete(_ log: MealLog, context: ModelContext) throws {
        let recordName = log.cloudRecordName
        context.delete(log)
        try context.save()
        if let recordName {
            Task { await cloud.delete(recordName: recordName) }
        }
    }

    func seedDemoMealsIfEmpty(context: ModelContext) {
        let descriptor = FetchDescriptor<MealLog>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }

        let samples: [(String, Double, Double, Double, Double, Double)] = [
            ("Oatmeal with banana", 320, 12, 54, 7, 280),
            ("Grilled chicken salad", 410, 38, 18, 18, 320),
            ("Salmon bowl", 560, 42, 48, 20, 400)
        ]
        for (index, sample) in samples.enumerated() {
            let log = MealLog(
                createdAt: Calendar.current.date(byAdding: .hour, value: -4 + index, to: .now) ?? .now,
                title: sample.0,
                calories: sample.1,
                protein: sample.2,
                carbs: sample.3,
                fat: sample.4,
                portionGrams: sample.5,
                confidence: 0.62,
                notes: "Demo sample",
                needsCloudSync: false
            )
            context.insert(log)
        }
        try? context.save()
    }

    func refreshFromCloudIfPossible() async {
        do {
            let remote = try await cloud.fetchRecent()
            cloudStatusMessage = remote.isEmpty ? "iCloud ready — no remote logs yet" : "Synced \(remote.count) cloud logs"
        } catch {
            cloudStatusMessage = "Local store active (CloudKit unavailable in this session)"
        }
    }

    func pushPending(context: ModelContext) async {
        let descriptor = FetchDescriptor<MealLog>(
            predicate: #Predicate { $0.needsCloudSync == true },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        guard let pending = try? context.fetch(descriptor) else { return }
        for log in pending.prefix(20) {
            do {
                let snapshot = MealLogSnapshot(log)
                let name = try await cloud.upsert(snapshot)
                log.cloudRecordName = name
                log.needsCloudSync = false
            } catch {
                cloudStatusMessage = "Saved locally — will retry iCloud sync later"
                break
            }
        }
        try? context.save()
    }
}
