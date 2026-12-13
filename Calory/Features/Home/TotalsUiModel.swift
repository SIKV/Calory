import Foundation
import SwiftData

nonisolated struct TotalsUiModel {
    let kcal: String
    let entries: Int
    let protein: Double
    let proteinFormatted: String
    let fat: Double
    let fatFormatted: String
    let carbs: Double
    let carbsFormatted: String
    let grams: String
    
    static let zero = TotalsUiModel(kcal: 0, entries: 0, protein: 0, fat: 0, carbs: 0, grams: 0)
    
    init(kcal: Double, entries: Int, protein: Double, fat: Double, carbs: Double,  grams: Double) {
        self.kcal = kcal.formatted(.number.precision(.fractionLength(0...2)))
        self.entries = entries
        self.protein = protein
        self.proteinFormatted = protein.formatted(.number.precision(.fractionLength(0...2)))
        self.fat = fat
        self.fatFormatted = fat.formatted(.number.precision(.fractionLength(0...2)))
        self.carbs = carbs
        self.carbsFormatted = carbs.formatted(.number.precision(.fractionLength(0...2)))
        self.grams = grams.formatted(.number.precision(.fractionLength(0...2)))
    }
}
