import Testing

@testable import Calory

@MainActor
struct AddFoodFieldTests {

    @Test func nextFollowsTheOrderOnScreen() {
        #expect(AddFoodField.grams.next == .calories)
        #expect(AddFoodField.calories.next == .protein)
        #expect(AddFoodField.protein.next == .fat)
        #expect(AddFoodField.fat.next == .carbs)
        #expect(AddFoodField.carbs.next == nil)
    }
}
