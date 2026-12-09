import Foundation
import Observation

@MainActor
@Observable
final class AddFoodViewModel {
    private let foodRepository: FoodRepository
    
    init(foodRepository: FoodRepository) {
        self.foodRepository = foodRepository
    }
    
    // Raw text from the fields (per 100 g)
    var gramsText = ""
    var caloriesText = ""
    var proteinText = ""
    var fatText = ""
    var carbsText = ""
    
    var per100g: Nutrients {
        Nutrients(
            calories: Self.parse(caloriesText) ?? 0,
            protein: Self.parse(proteinText) ?? 0,
            fat: Self.parse(fatText) ?? 0,
            carbs: Self.parse(carbsText) ?? 0
        )
    }
    
    var grams: Double? {
        guard let w = Self.parse(gramsText), w > 0 else { return nil }
        return w
    }
    
    /// Totals for the amount actually eaten
    var total: Nutrients {
        guard let grams else { return .zero }
        return per100g.scaled(by: grams / 100)
    }
    
    var canSave: Bool {
        grams != nil && per100g != .zero
    }
    
    func save() async {
        let total = total
        guard let grams = grams else { return }
        let date = Date.now
        
        let food = Food(
            id: UUID(),
            date: date,
            logicalDay: LogicalDay(date, dayStartHour: 4), // FIXME: Use value from settings.
            name: "", // Not used for now.
            grams: grams,
            calories: total.calories,
            protein: total.protein,
            fat: total.fat,
            carbs: total.carbs
        )
        
        do {
            try await foodRepository.add(food)
        } catch {
            // FIXME: Handle errors.
        }
    }
    
    /// Accepts both "12.5" and "12,5" (comma-decimal locales)
    private static func parse(_ text: String) -> Double? {
        let normalized = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value >= 0 else { return nil }
        return value
    }
}
