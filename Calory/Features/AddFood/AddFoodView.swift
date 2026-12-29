import SwiftUI

// MARK: - Field

enum AddFoodField: CaseIterable, Hashable {
    case grams, calories, protein, fat, carbs

    var title: LocalizedStringResource {
        switch self {
        case .grams: .addFoodWeightEaten
        case .calories: .commonCalories
        case .protein: .commonMacronutrientProtein
        case .fat: .commonMacronutrientFat
        case .carbs: .commonMacronutrientCarbs
        }
    }

    var unit: LocalizedStringResource {
        self == .calories ? .commonKilocaloriesShort : .commonMacronutrientUnit
    }

    /// The largest accepted value. Nutrients are per 100 g; pure fat is about 900 kcal.
    var maxValue: Double {
        switch self {
        case .grams: 10_000
        case .calories: 1_000
        case .protein, .fat, .carbs: 100
        }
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
    @State private var viewModel: AddFoodViewModel
    @FocusState private var focusedField: AddFoodField?

    init(appSettings: AppSettings, foodRepository: FoodRepository) {
        _viewModel = State(
            initialValue: AddFoodViewModel(
                appSettings: appSettings,
                foodRepository: foodRepository
            ))
    }

    var body: some View {
        List {
            Section {
                AddFoodInputRow(
                    icon: .symbol(.iconWeight),
                    title: AddFoodField.grams.title,
                    unit: AddFoodField.grams.unit,
                    style: .prominent,
                    field: .grams,
                    error: error(for: .grams),
                    text: $viewModel.gramsText,
                    focus: $focusedField
                )
            }
            Section(.addFoodPer100G) {
                AddFoodInputRow(
                    icon: .symbol(.iconCalories, color: .red),
                    title: AddFoodField.calories.title,
                    unit: AddFoodField.calories.unit,
                    field: .calories,
                    error: error(for: .calories),
                    text: $viewModel.kcalText,
                    focus: $focusedField
                )
                AddFoodInputRow(
                    icon: .dot(Macronutrient.protein.color),
                    title: AddFoodField.protein.title,
                    unit: AddFoodField.protein.unit,
                    field: .protein,
                    error: error(for: .protein),
                    text: $viewModel.proteinText,
                    focus: $focusedField
                )
                AddFoodInputRow(
                    icon: .dot(Macronutrient.fat.color),
                    title: AddFoodField.fat.title,
                    unit: AddFoodField.fat.unit,
                    field: .fat,
                    error: error(for: .fat),
                    text: $viewModel.fatText,
                    focus: $focusedField
                )
                AddFoodInputRow(
                    icon: .dot(Macronutrient.carbs.color),
                    title: AddFoodField.carbs.title,
                    unit: AddFoodField.carbs.unit,
                    field: .carbs,
                    error: error(for: .carbs),
                    text: $viewModel.carbsText,
                    focus: $focusedField
                )
            }

            Section(.addFoodSummaryTitle) {
                let total = viewModel.total

                AddFoodSummaryView(
                    kcal: total.kcal,
                    protein: total.protein,
                    fat: total.fat,
                    carbs: total.carbs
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
                    Task { @MainActor in
                        if await viewModel.save() {
                            router.dismissSheet()
                        }
                    }
                }
                .disabled(!viewModel.canSave)
            }
        }
        .alert(Text(.commonErrorTitle), isPresented: $viewModel.showError) {
            Button(.commonOk, role: .cancel) {}
        } message: {
            Text(.commonErrorDescription)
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
                        Button(.addFoodButtonHideKeyboard, systemImage: .iconHideKeyboard) {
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
            focusedField = .grams
        }
    }

    private func error(for field: AddFoodField) -> LocalizedStringResource? {
        guard viewModel.isInvalid(field) else { return nil }
        return .addFoodErrorInvalidValue(max: field.maxValue.formatted(), unit: String(localized: field.unit))
    }
}

#Preview {
    let dependencies = AppDependencies.preview()

    AddFoodView(
        appSettings: dependencies.appSettings,
        foodRepository: dependencies.foodRepository
    )
}
