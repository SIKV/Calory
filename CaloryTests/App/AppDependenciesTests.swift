import Foundation
import Testing

@testable import Calory

@MainActor
struct AppDependenciesTests {

    @Test func previewServesSeededFood() async throws {
        let day = LogicalDay(2026_11_16)
        let food = Food(
            id: UUID(), date: .now, logicalDay: day, name: "",
            grams: 100, kcal: 77, protein: 0, fat: 0, carbs: 0
        )
        let dependencies = AppDependencies.preview(seed: [food])

        var iterator = dependencies.foodRepository.foods(on: day).makeAsyncIterator()

        #expect(try await iterator.next()?.map(\.id) == [food.id])
    }
}
