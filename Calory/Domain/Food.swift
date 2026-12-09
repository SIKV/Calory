import Foundation
import SwiftData

nonisolated struct Food: Identifiable, Hashable, Sendable {
    let id: UUID
    /// The exact moment the entry was logged.
    var date: Date
    /// The day this entry counts toward, as `yyyyMMdd` (e.g. `2026_11_16`).
    ///
    /// This is usually the calendar day of `date`, but not always: the app's
    /// day starts at `dayStartHour`, not at midnight.
    /// Entries logged before that hour belong to the previous day.
    var logicalDay: LogicalDay
    var name: String
    var grams: Double
    var calories: Double
    var protein: Double
    var fat: Double
    var carbs: Double
}
