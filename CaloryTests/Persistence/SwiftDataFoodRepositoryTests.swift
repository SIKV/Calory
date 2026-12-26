import Foundation
import SwiftData
import Testing
@testable import Calory

@MainActor
struct SwiftDataFoodRepositoryTests {
    private let day = LogicalDay(2026_11_16)
    
    private func food() -> Food {
        Food(
            id: UUID(), date: .now, logicalDay: day, name: "",
            grams: 100, kcal: 77, protein: 0, fat: 0, carbs: 0
        )
    }
    
    private func firstFoods(_ repository: SwiftDataFoodRepository) async throws -> [Food]? {
        for try await foods in repository.foods(on: day) { return foods }
        return nil
    }
    
    @Test func addedFoodIsReturnedForItsDay() async throws {
        let container = try ModelContainer(
            for: FoodModel.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let repository = SwiftDataFoodRepository(modelContainer: container)
        let food = food()
        
        try await repository.add(food)
        
        #expect(try await firstFoods(repository)?.map(\.id) == [food.id])
    }
    
    @Test func failedAddThrowsAndLeavesNothingPending() async throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "test.store")
        
        // Create the store, then reopen it read-only so that saving fails.
        _ = try ModelContainer(for: FoodModel.self, configurations: ModelConfiguration(url: url))
        let container = try ModelContainer(
            for: FoodModel.self, configurations: ModelConfiguration(url: url, allowsSave: false)
        )
        let repository = SwiftDataFoodRepository(modelContainer: container)
        
        await #expect(throws: (any Error).self) {
            try await repository.add(food())
        }
        #expect(try await firstFoods(repository)?.isEmpty == true)
    }
}
