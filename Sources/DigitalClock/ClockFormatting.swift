import Foundation

/// Helper that keeps all date and time formatting in one place.
enum ClockFormatting {
    static let calendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = .current
        return cal
    }()

    static func dateString(
        for date: Date,
        showDate: Bool = true,
        showWeekday: Bool = true,
        locale: Locale = .autoupdatingCurrent
    ) -> String {
        guard showDate || showWeekday else { return "" }
        var style = Date.FormatStyle(locale: locale)
        if showDate {
            style = style.year().month(.wide).day()
        }
        if showWeekday {
            style = style.weekday(.wide)
        }
        return date.formatted(style)
    }

    /// Returns HH:MM(:SS) and AM/PM. Uses a 12-hour display when
    /// hour24 is false.
    static func timeParts(
        for date: Date,
        hour24: Bool,
        showSeconds: Bool,
        timeZone: TimeZone = .current
    ) -> (hour: String, minute: String, second: String, ampm: String?) {
        var cal = calendar
        cal.timeZone = timeZone
        let c = cal.dateComponents([.hour, .minute, .second], from: date)
        let h = c.hour ?? 0
        let m = c.minute ?? 0
        let s = c.second ?? 0

        if hour24 {
            return (String(format: "%02d", h), String(format: "%02d", m), String(format: "%02d", s), nil)
        } else {
            let ampm = h < 12 ? "AM" : "PM"
            let h12 = h % 12 == 0 ? 12 : h % 12
            return (String(format: "%02d", h12), String(format: "%02d", m), String(format: "%02d", s), ampm)
        }
    }

    static func hhmm(for date: Date, timeZone: TimeZone) -> String {
        let p = timeParts(for: date, hour24: true, showSeconds: false, timeZone: timeZone)
        return "\(p.hour):\(p.minute)"
    }

    /// Returns the millisecond part (000-999).
    static func milliseconds(for date: Date) -> Int {
        Int(date.timeIntervalSince1970.truncatingRemainder(dividingBy: 1) * 1000)
    }
}
