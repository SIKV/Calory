import Foundation
import Testing

@testable import Calory

struct TotalsUiModelTests {

    @Test func formatsTextAndKeepsExactMacros() {
        let totals = TotalsUiModel(kcal: 1234.567, entries: 3, protein: 50.126, fat: 25.5, carbs: 80, grams: 300.004)

        // Expected values are formatted too, since separators depend on the locale.
        #expect(totals.kcal == 1234.57.formatted())
        #expect(totals.entries == 3)
        #expect(totals.proteinFormatted == 50.13.formatted())
        #expect(totals.fatFormatted == 25.5.formatted())
        #expect(totals.carbsFormatted == 80.formatted())
        #expect(totals.grams == 300.formatted())

        // The chart draws from the unrounded values.
        #expect(totals.protein == 50.126)
        #expect(totals.fat == 25.5)
        #expect(totals.carbs == 80)
    }
}
