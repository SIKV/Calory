import Foundation
import SwiftData

@Model
nonisolated final class FoodModel {
    @Attribute(.unique) var id: UUID
    /// The exact moment the entry was logged.
    var date: Date
    /// The day this entry counts toward, as `yyyyMMdd` (e.g. `2026_11_16`).
    ///
    /// This is usually the calendar day of `date`, but not always: the app's
    /// day starts at `dayStartHour`, not at midnight.
    /// Entries logged before that hour belong to the previous day.
    var logicalDay: Int
    var name: String
    var grams: Double
    var calories: Double
    var protein: Double
    var fat: Double
    var carbs: Double
    
    init(id: UUID, date: Date, logicalDay: Int, name: String, grams: Double, calories: Double, protein: Double, fat: Double, carbs: Double) {
        self.id = id
        self.date = date
        self.logicalDay = logicalDay
        self.name = name
        self.grams = grams
        self.calories = calories
        self.protein = protein
        self.fat = fat
        self.carbs = carbs
    }
}

extension FoodModel {
    convenience init(_ food: Food) {
        self.init(
            id: food.id,
            date: food.date,
            logicalDay: food.logicalDay.rawValue,
            name: food.name,
            grams: food.grams,
            calories: food.calories,
            protein: food.protein,
            fat: food.fat,
            carbs: food.carbs
        )
    }
    
    var domain: Food {
        Food(
            id: id,
            date: date,
            logicalDay: LogicalDay(logicalDay),
            name: name,
            grams: grams,
            calories: calories,
            protein: protein,
            fat: fat,
            carbs: carbs
        )
    }
}
