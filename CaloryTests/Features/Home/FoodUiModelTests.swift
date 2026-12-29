import Foundation
import Testing

@testable import Calory

struct FoodUiModelTests {

    @Test func formatsEachValueWithUpToTwoDecimals() {
        let food = Food(
            id: UUID(), date: .now, logicalDay: LogicalDay(2026_11_16), name: "",
            grams: 150, kcal: 247.504, protein: 46.5, fat: 5.417, carbs: 0
        )

        let model = FoodUiModel(food: food)

        // Expected values are formatted too, since the decimal separator depends on the locale.
        #expect(model.id == food.id)
        #expect(model.grams == 150.formatted())
        #expect(model.kcal == 247.5.formatted())
        #expect(model.protein == 46.5.formatted())
        #expect(model.fat == 5.42.formatted())
        #expect(model.carbs == 0.formatted())
    }
}
