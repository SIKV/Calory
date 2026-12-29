import Foundation
import Testing

@testable import Calory

struct FoodModelTests {

    @Test func convertingToModelAndBackKeepsEveryValue() {
        // Every number is different, so swapped fields are caught.
        let food = Food(
            id: UUID(), date: Date(timeIntervalSince1970: 1_000), logicalDay: LogicalDay(2026_11_16), name: "Rice",
            grams: 1, kcal: 2, protein: 3, fat: 4, carbs: 5
        )

        let model = FoodModel(food)

        #expect(model.logicalDay == 2026_11_16)
        #expect(model.protein == 3)
        #expect(model.fat == 4)
        #expect(model.carbs == 5)
        #expect(model.domain == food)
    }
}
