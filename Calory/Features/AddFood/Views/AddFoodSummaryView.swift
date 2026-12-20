import SwiftUI

struct AddFoodSummaryView: View {
    let kcal: Double
    let protein: Double
    let fat: Double
    let carbs: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline) {
                Text(kcal, format: .number.precision(.fractionLength(0...1)))
                    .font(.system(size: 40, weight: .bold))
                Text(.commonKilocaloriesShort)
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
            }
            HStack {
                Circle()
                    .fill(Macronutrient.protein.color)
                    .frame(width: Macronutrient.frameSize, height: Macronutrient.frameSize)
                Text(protein, format: .number.precision(.fractionLength(0...1)))
                Text(.commonMacronutrientUnit)
                
                Spacer()
                
                Circle()
                    .fill(Macronutrient.fat.color)
                    .frame(width: Macronutrient.frameSize, height: Macronutrient.frameSize)
                Text(fat, format: .number.precision(.fractionLength(0...1)))
                Text(.commonMacronutrientUnit)
                
                Spacer()
                
                Circle()
                    .fill(Macronutrient.carbs.color)
                    .frame(width: Macronutrient.frameSize, height: Macronutrient.frameSize)
                Text(carbs, format: .number.precision(.fractionLength(0...1)))
                Text(.commonMacronutrientUnit)
                
                Spacer()
            }
        }
        .padding(.horizontal, Spacing.s)
    }
}

#Preview {
    AddFoodSummaryView(kcal: 400, protein: 100, fat: 25, carbs: 250)
}
