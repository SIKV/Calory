import Foundation
import Observation

@MainActor
@Observable
final class AddFoodViewModel {
    private let appSettings: AppSettings
    private let foodRepository: FoodRepository

    init(appSettings: AppSettings, foodRepository: FoodRepository) {
        self.appSettings = appSettings
        self.foodRepository = foodRepository
    }

    // Raw text from the fields (per 100 g)
    var gramsText = ""
    var kcalText = ""
    var proteinText = ""
    var fatText = ""
    var carbsText = ""

    var showError = false
    private(set) var isSaving = false

    var per100g: Nutrients {
        Nutrients(
            kcal: value(of: .calories) ?? 0,
            protein: value(of: .protein) ?? 0,
            fat: value(of: .fat) ?? 0,
            carbs: value(of: .carbs) ?? 0
        )
    }

    var grams: Double? {
        guard let w = value(of: .grams), w > 0 else { return nil }
        return w
    }

    /// Totals for the amount actually eaten
    var total: Nutrients {
        guard let grams else { return .zero }
        return per100g.scaled(by: grams / 100)
    }

    var canSave: Bool {
        !isSaving && grams != nil && per100g != .zero && !AddFoodField.allCases.contains(where: isInvalid)
    }

    /// True when the field has text that isn't a number within the field's limit. Empty fields are valid.
    func isInvalid(_ field: AddFoodField) -> Bool {
        !text(of: field).trimmingCharacters(in: .whitespaces).isEmpty && value(of: field) == nil
    }

    /// Returns whether the entry was saved. On failure, sets `showError`.
    func save() async -> Bool {
        let total = total
        guard canSave, let grams else { return false }

        isSaving = true
        defer { isSaving = false }

        let date = Date.now

        let food = Food(
            id: UUID(),
            date: date,
            logicalDay: appSettings.logicalDay(for: date),
            name: "",  // Not used for now.
            grams: grams,
            kcal: total.kcal,
            protein: total.protein,
            fat: total.fat,
            carbs: total.carbs
        )

        do {
            try await foodRepository.add(food)
            return true
        } catch {
            showError = true
            return false
        }
    }

    private func text(of field: AddFoodField) -> String {
        switch field {
        case .grams: gramsText
        case .calories: kcalText
        case .protein: proteinText
        case .fat: fatText
        case .carbs: carbsText
        }
    }

    private func value(of field: AddFoodField) -> Double? {
        guard let value = Self.parse(text(of: field)), value <= field.maxValue else { return nil }
        return value
    }

    /// Accepts both "12.5" and "12,5" (comma-decimal locales)
    private static func parse(_ text: String) -> Double? {
        let normalized =
            text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        // `Double` also reads "inf", "nan", "1e5" and hex, so allow only digits and a separator.
        guard normalized.allSatisfy({ "0123456789.".contains($0) }) else { return nil }
        return Double(normalized)
    }
}
