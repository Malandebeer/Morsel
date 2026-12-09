import SwiftUI
import SwiftData

@main
struct MorselApp: App {
    @State private var appModel = AppModel()

    private let modelContainer: ModelContainer = {
        let schema = Schema([MealLog.self])
        // Keep SwiftData local — CloudKit sync is handled explicitly via CloudKitMealRepository.
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            cloudKitDatabase: .none
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Last-resort in-memory store so the UI still boots if disk store fails.
            let memory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
            return try! ModelContainer(for: schema, configurations: [memory])
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appModel)
                .preferredColorScheme(.dark)
        }
        .modelContainer(modelContainer)
    }
}
