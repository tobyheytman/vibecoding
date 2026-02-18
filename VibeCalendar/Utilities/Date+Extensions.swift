import Foundation

extension Date {
    var startOfMonth: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: self)) ?? self
    }

    var endOfMonth: Date {
        Calendar.current.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) ?? self
    }

    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var endOfDay: Date {
        Calendar.current.date(byAdding: DateComponents(day: 1, second: -1), to: startOfDay) ?? self
    }

    /// Start of the week (based on calendar firstWeekday).
    var startOfWeek: Date {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: self)
        let delta = (weekday - cal.firstWeekday + 7) % 7
        return cal.date(byAdding: .day, value: -delta, to: startOfDay) ?? startOfDay
    }

    var endOfWeek: Date {
        Calendar.current.date(byAdding: DateComponents(day: 7, second: -1), to: startOfWeek) ?? self
    }

    func daysInMonth() -> Int {
        Calendar.current.range(of: .day, in: .month, for: self)?.count ?? 0
    }

    /// Number of leading empty cells before the first day (0–6) for a 7-column grid.
    func firstWeekdayOffset() -> Int {
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: startOfMonth)
        return (weekday - cal.firstWeekday + 7) % 7
    }

    func dateByAdding(months delta: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: delta, to: self) ?? self
    }

    func dateByAdding(days delta: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: delta, to: self) ?? self
    }

    func dateByAdding(weeks delta: Int) -> Date {
        Calendar.current.date(byAdding: .weekOfYear, value: delta, to: self) ?? self
    }

    /// All seven dates (startOfDay) in the week containing this date.
    func datesInWeek() -> [Date] {
        (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: startOfWeek) }
    }

    /// Format for month/year title (e.g. "February 2026").
    var monthYearString: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: self)
    }

    /// Short date for day cells (e.g. "Feb 18").
    var shortDateString: String {
        let f = DateFormatter()
        f.dateFormat = "EEE M/d"
        return f.string(from: self)
    }

    /// Time only (e.g. "9:00 AM").
    var timeString: String {
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: self)
    }

    /// Full date for accessibility (e.g. "Wednesday, February 18, 2026").
    var accessibilityDateString: String {
        let f = DateFormatter()
        f.dateStyle = .long
        f.timeStyle = .none
        return f.string(from: self)
    }
}
