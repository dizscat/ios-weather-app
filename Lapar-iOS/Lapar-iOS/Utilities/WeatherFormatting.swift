import Foundation

enum WeatherFormatting {
    static func temperature(_ value: Double) -> String {
        "\(Int(value.rounded()))°"
    }

    static func humidity(_ value: Int) -> String {
        "\(value)%"
    }

    static func windSpeed(_ value: Double) -> String {
        String(format: "%.1f m/s", value)
    }

    static func hourString(for date: Date, timezoneOffset: Int) -> String {
        formatter(
            format: "ha",
            timezoneOffset: timezoneOffset
        ).string(from: date)
    }

    static func dayString(for date: Date, timezoneOffset: Int) -> String {
        formatter(
            format: "EEE",
            timezoneOffset: timezoneOffset
        ).string(from: date)
    }

    static func updatedString(for date: Date, timezoneOffset: Int) -> String {
        formatter(
            format: "h:mm a",
            timezoneOffset: timezoneOffset
        ).string(from: date)
    }

    private static func formatter(format: String, timezoneOffset: Int) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = format
        formatter.timeZone = TimeZone(secondsFromGMT: timezoneOffset)
        return formatter
    }
}

extension Calendar {
    static func weatherCalendar(timezoneOffset: Int) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: timezoneOffset) ?? .current
        return calendar
    }
}
