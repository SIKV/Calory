import Testing

@testable import Calory

@MainActor
struct NutrientsTests {
    private let nutrients = Nutrients(kcal: 200, protein: 10, fat: 4, carbs: 30)

    @Test func scalesEveryValue() {
        #expect(nutrients.scaled(by: 1.5) == Nutrients(kcal: 300, protein: 15, fat: 6, carbs: 45))
    }

    @Test func scalingByZeroGivesZero() {
        #expect(nutrients.scaled(by: 0) == .zero)
    }
}
