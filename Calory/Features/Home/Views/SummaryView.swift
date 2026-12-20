import SwiftUI

struct SummaryView: View {
    private let totals: TotalsUiModel
    
    init(totals: TotalsUiModel) {
        self.totals = totals
    }
    
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text(.homeSummaryTitle)
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                    Text(totals.kcal)
                        .font(.system(size: 50, weight: .black))
                    Text(.homeSummarySubtitle(entries: totals.entries))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                DonutRingView(
                    segments: [
                        .init(value: totals.protein, color: Macronutrient.protein.color),
                        .init(value: totals.fat, color: Macronutrient.fat.color),
                        .init(value: totals.carbs, color: Macronutrient.carbs.color),
                    ]
                )
                .frame(width: 100, height: 100)
            }
            Divider()
            HStack {
                MacronutrientStatView(
                    title: .commonMacronutrientProtein,
                    value: totals.proteinFormatted,
                    unit: .commonMacronutrientUnit,
                    color: Macronutrient.protein.color,
                )
                Spacer()
                MacronutrientStatView(
                    title: .commonMacronutrientFat,
                    value: totals.fatFormatted,
                    unit: .commonMacronutrientUnit,
                    color: Macronutrient.fat.color
                )
                Spacer()
                MacronutrientStatView(
                    title: .commonMacronutrientCarbs,
                    value: totals.carbsFormatted,
                    unit: .commonMacronutrientUnit,
                    color: Macronutrient.carbs.color
                )
            }
            .padding()
        }
    }
}

#Preview {
    let totals = TotalsUiModel(kcal: 100, entries: 5, protein: 50, fat: 25, carbs: 25, grams: 300)
    
    SummaryView(
        totals: totals
    )
    .padding()
}
