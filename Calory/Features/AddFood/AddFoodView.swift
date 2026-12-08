import SwiftUI

// MARK: - Field

enum AddFoodField: CaseIterable, Hashable {
    case weight, calories, protein, fat, carbs
    
    var title: LocalizedStringResource {
        switch self {
        case .weight: .addFoodWeightEaten
        case .calories: .calories
        case .protein: .macronutrientProtein
        case .fat: .macronutrientFat
        case .carbs: .macronutrientCarbs
        }
    }
    
    var unit: LocalizedStringResource {
        self == .calories ? .kilocaloriesShort : .macronutrientUnit
    }
    
    var next: AddFoodField? {
        let all = Self.allCases
        guard let i = all.firstIndex(of: self), i + 1 < all.count else { return nil }
        return all[i + 1]
    }
}

// MARK: - View

struct AddFoodView: View {
    @Environment(Router.self) private var router
    
    @State private var weightText = ""
    @State private var caloriesText = ""
    @State private var proteinText = ""
    @State private var fatText = ""
    @State private var carbsText = ""
    
    @FocusState private var focusedField: AddFoodField?
    
    var body: some View {
        List {
            Section {
                AddFoodInputRow(
                    icon: .symbol(.iconWeight),
                    title: AddFoodField.weight.title,
                    unit: AddFoodField.weight.unit,
                    style: .prominent,
                    field: .weight,
                    text: $weightText,
                    focus: $focusedField
                )
            }
            Section(.addFoodPer100G) {
                AddFoodInputRow(
                    icon: .symbol(.iconCalories, color: .red),
                    title: AddFoodField.calories.title,
                    unit: AddFoodField.calories.unit,
                    field: .calories,
                    text: $caloriesText,
                    focus: $focusedField
                )
                AddFoodInputRow(
                    icon: .dot(Macronutrient.protein.color),
                    title: AddFoodField.protein.title,
                    unit: AddFoodField.protein.unit,
                    field: .protein,
                    text: $proteinText,
                    focus: $focusedField
                )
                AddFoodInputRow(
                    icon: .dot(Macronutrient.fat.color),
                    title: AddFoodField.fat.title,
                    unit: AddFoodField.fat.unit,
                    field: .fat,
                    text: $fatText,
                    focus: $focusedField
                )
                AddFoodInputRow(
                    icon: .dot(Macronutrient.carbs.color),
                    title: AddFoodField.carbs.title,
                    unit: AddFoodField.carbs.unit,
                    field: .carbs,
                    text: $carbsText,
                    focus: $focusedField
                )
            }
            
            // FIXME: Use real data.
            Section(.addFoodSummaryTitle) {
                AddFoodSummaryView(
                    kcal: 467,
                    protein: 20,
                    fat: 8,
                    carbs: 79
                )
            }
        }
        .navigationTitle(.addFoodTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .close) {
                    router.dismissSheet()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    router.dismissSheet()
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let field = focusedField {
                HStack {
                    Spacer()
                    if let next = field.next {
                        Button(next.title, systemImage: .iconArrowDown) {
                            focusedField = next
                        }
                        .buttonStyle(.glassProminent)
                    } else {
                        Button("Hide keyboard", systemImage: .iconHideKeyboard) {
                            focusedField = nil
                        }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.glass)
                    }
                }
                .padding()
                .animation(.snappy, value: focusedField)
            }
        }
        .onAppear {
            focusedField = .weight
        }
    }
}

#Preview {
    AddFoodView()
}
