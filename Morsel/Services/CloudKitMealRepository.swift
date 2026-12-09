import CloudKit
import Foundation

/// CloudKit-backed meal log sync. Gracefully fails when iCloud/account isn't available (common on Simulator free team).
actor CloudKitMealRepository {
    private let container = CKContainer(identifier: "iCloud.com.watermelonweb.morsel")
    private var database: CKDatabase { container.privateCloudDatabase }

    func upsert(_ log: MealLogSnapshot) async throws -> String {
        let recordID = CKRecord.ID(recordName: log.cloudRecordName ?? log.id.uuidString)
        let record: CKRecord
        if let existing = try? await database.record(for: recordID) {
            record = existing
        } else {
            record = CKRecord(recordType: "MealLog", recordID: recordID)
        }

        record["title"] = log.title as CKRecordValue
        record["createdAt"] = log.createdAt as CKRecordValue
        record["calories"] = log.calories as CKRecordValue
        record["protein"] = log.protein as CKRecordValue
        record["carbs"] = log.carbs as CKRecordValue
        record["fat"] = log.fat as CKRecordValue
        record["portionGrams"] = log.portionGrams as CKRecordValue
        record["confidence"] = log.confidence as CKRecordValue
        record["notes"] = log.notes as CKRecordValue
        if let foodID = log.foodID {
            record["foodID"] = foodID as CKRecordValue
        }

        let saved = try await database.save(record)
        return saved.recordID.recordName
    }

    func fetchRecent(limit: Int = 50) async throws -> [MealLogSnapshot] {
        let query = CKQuery(recordType: "MealLog", predicate: NSPredicate(value: true))
        query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        let (results, _) = try await database.records(matching: query, resultsLimit: limit)
        return results.compactMap { _, result in
            guard let record = try? result.get() else { return nil }
            return MealLogSnapshot(record: record)
        }
    }

    func delete(recordName: String) async {
        let id = CKRecord.ID(recordName: recordName)
        _ = try? await database.deleteRecord(withID: id)
    }
}

struct MealLogSnapshot: Sendable {
    var id: UUID
    var cloudRecordName: String?
    var title: String
    var createdAt: Date
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var portionGrams: Double
    var confidence: Double
    var notes: String
    var foodID: String?

    init(_ log: MealLog) {
        id = log.id
        cloudRecordName = log.cloudRecordName
        title = log.title
        createdAt = log.createdAt
        calories = log.calories
        protein = log.protein
        carbs = log.carbs
        fat = log.fat
        portionGrams = log.portionGrams
        confidence = log.confidence
        notes = log.notes
        foodID = log.foodID
    }

    init?(record: CKRecord) {
        guard let title = record["title"] as? String,
              let createdAt = record["createdAt"] as? Date else { return nil }
        id = UUID(uuidString: record.recordID.recordName) ?? UUID()
        cloudRecordName = record.recordID.recordName
        self.title = title
        self.createdAt = createdAt
        calories = record["calories"] as? Double ?? 0
        protein = record["protein"] as? Double ?? 0
        carbs = record["carbs"] as? Double ?? 0
        fat = record["fat"] as? Double ?? 0
        portionGrams = record["portionGrams"] as? Double ?? 0
        confidence = record["confidence"] as? Double ?? 0
        notes = record["notes"] as? String ?? ""
        foodID = record["foodID"] as? String
    }
}
