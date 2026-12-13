import Foundation
import SwiftData

nonisolated struct FoodUiModel: Identifiable, Hashable, Sendable {
    let id: UUID
    let time: String
    let kcal: String
    let grams: String
    let protein: String
    let fat: String
    let carbs: String
    
    init(food: Food) {
        self.id = food.id
        self.time = food.date.formatted(date: .omitted, time: .shortened)
        self.kcal = food.kcal.formatted(.number.precision(.fractionLength(0...2)))
        self.grams = food.grams.formatted(.number.precision(.fractionLength(0...2)))
        self.protein = food.protein.formatted(.number.precision(.fractionLength(0...2)))
        self.fat = food.fat.formatted(.number.precision(.fractionLength(0...2)))
        self.carbs = food.carbs.formatted(.number.precision(.fractionLength(0...2)))
    }
}
