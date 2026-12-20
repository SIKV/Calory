import SwiftUI

private struct MacroLabel: View {
    let macro: Macronutrient
    let value: String

    var body: some View {
        HStack {
            Circle()
                .fill(macro.color)
                .frame(width: Macronutrient.frameSize / 1.2, height: Macronutrient.frameSize / 1.2)
            Text(.commonGramsShortWithValue(value: value))
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}

struct FoodEntryView: View {
    private let food: FoodUiModel
    
    init(food: FoodUiModel) {
        self.food = food
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack {
                    Text(.commonKilocaloriesShortWithValue(value: food.kcal))
                        .font(.title3.bold())
                    Text(.commonDotDelimiter)
                        .font(.title3.bold())
                        .foregroundStyle(.secondary)
                    Text(.commonGramsShortWithValue(value: food.grams))
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: Spacing.l) {
                    MacroLabel(macro: .protein, value: food.protein)
                    MacroLabel(macro: .fat, value: food.fat)
                    MacroLabel(macro: .carbs, value: food.carbs)
                }
            }
            Spacer()
            Text(food.time)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    let food = Food(
        id: UUID(),
        date: .now,
        logicalDay: LogicalDay(0),
        name: "",
        grams: 100,
        kcal: 165,
        protein: 31,
        fat: 3.6,
        carbs: 0
    )
    let foodUiModel = FoodUiModel(food: food)
    
    FoodEntryView(food: foodUiModel)
}
