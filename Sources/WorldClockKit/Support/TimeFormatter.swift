import Foundation

public enum TimeFormatter {
    public static func clockString(
        for date: Date,
        in timeZone: TimeZone,
        precision: DisplayPrecision,
        uses24Hour: Bool = true
    ) -> String {
        var style = Date.FormatStyle()
            .hour(.twoDigits(amPM: uses24Hour ? .omitted : .abbreviated))
            .minute(.twoDigits)
        if precision != .minute {
            style = style.second(.twoDigits)
        }
        style.timeZone = timeZone
        var value = date.formatted(style)

        if precision == .millisecond {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = timeZone
            let milliseconds = calendar.component(.nanosecond, from: date) / 1_000_000
            value += String(format: ".%03d", milliseconds)
        }
        return value
    }

    public static func dateString(for date: Date, in timeZone: TimeZone) -> String {
        var style = Date.FormatStyle()
            .year(.defaultDigits)
            .month(.twoDigits)
            .day(.twoDigits)
            .weekday(.abbreviated)
        style.locale = Locale(identifier: "zh_CN")
        style.timeZone = timeZone
        return date.formatted(style)
    }

    public static func dayRelation(for date: Date, in timeZone: TimeZone) -> String {
        var cityCalendar = Calendar(identifier: .gregorian)
        cityCalendar.timeZone = timeZone
        var localCalendar = Calendar(identifier: .gregorian)
        localCalendar.timeZone = CityCatalog.localCity().timeZone
        let cityComponents = cityCalendar.dateComponents([.year, .month, .day], from: date)
        let localComponents = localCalendar.dateComponents([.year, .month, .day], from: date)

        var markerCalendar = Calendar(identifier: .gregorian)
        markerCalendar.timeZone = TimeZone(secondsFromGMT: 0)!
        guard let cityMarker = markerCalendar.date(from: cityComponents),
              let localMarker = markerCalendar.date(from: localComponents) else {
            return ""
        }
        let days = markerCalendar.dateComponents([.day], from: localMarker, to: cityMarker).day ?? 0
        switch days {
        case -1: return "昨天"
        case 0: return "今天"
        case 1: return "明天"
        default: return days > 0 ? "+\(days)天" : "\(days)天"
        }
    }

    public static func offsetString(for date: Date, in timeZone: TimeZone) -> String {
        let seconds = timeZone.secondsFromGMT(for: date) - CityCatalog.localCity().timeZone.secondsFromGMT(for: date)
        guard seconds != 0 else { return "本地" }
        let sign = seconds >= 0 ? "+" : "−"
        let absolute = abs(seconds)
        return String(format: "%@%02d:%02d", sign, absolute / 3600, (absolute % 3600) / 60)
    }

    public static func utcOffsetString(for date: Date, in timeZone: TimeZone) -> String {
        let seconds = timeZone.secondsFromGMT(for: date)
        let sign = seconds >= 0 ? "+" : "−"
        let absolute = abs(seconds)
        return String(format: "UTC%@%02d:%02d", sign, absolute / 3600, (absolute % 3600) / 60)
    }
}
