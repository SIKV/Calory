import SwiftData

@MainActor
struct AppDependencies {
    let appSettings: AppSettings
    let foodRepository: FoodRepository
    let feedbackService: FeedbackService

    static func live() -> AppDependencies {
        make(container: makeContainer(inMemory: false))
    }

    static func preview(seed: [Food] = []) -> AppDependencies {
        let container = makeContainer(inMemory: true)
        let context = container.mainContext
        
        for entry in seed {
            context.insert(FoodModel(entry))
        }
        try? context.save()
        
        return make(container: container)
    }

    private static func make(container: ModelContainer) -> AppDependencies {
        AppDependencies(
            appSettings: AppSettings(),
            foodRepository: SwiftDataFoodRepository(modelContainer: container),
            feedbackService: FeedbackService()
        )
    }

    private static func makeContainer(inMemory: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: FoodModel.self, configurations: configuration)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
