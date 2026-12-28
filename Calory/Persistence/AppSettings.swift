import Foundation

nonisolated enum DayStartSetting {
    static let key = "dayStartHour"
    static let defaultValue = 0
    static let allowedHours = 0...6
}

@Observable
final class AppSettings {
    private let defaults: UserDefaults

    var dayStartHour: Int {
        didSet { defaults.set(dayStartHour, forKey: DayStartSetting.key) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let dayStartHourValue =
            defaults.object(
                forKey: DayStartSetting.key
            ) as? Int ?? DayStartSetting.defaultValue

        dayStartHour =
            DayStartSetting.allowedHours
                .contains(dayStartHourValue) ? dayStartHourValue : DayStartSetting.defaultValue
    }

    func logicalDay(for date: Date, calendar: Calendar = .current) -> LogicalDay {
        LogicalDay(date, dayStartHour: dayStartHour, calendar: calendar)
    }
}
