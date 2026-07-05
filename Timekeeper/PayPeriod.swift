import Foundation

struct PayPeriod {
    let startDate: Date
    let endDate: Date
    let periodIndex: Int

    static let anchorDate = Calendar.current.date(from: DateComponents(year: 2024, month: 1, day: 7))! // Sunday

    static func current() -> PayPeriod {
        let daysSinceAnchor = Calendar.current.dateComponents([.day], from: anchorDate, to: .now).day ?? 0
        let periodIndex = daysSinceAnchor / 14
        let startDate = Calendar.current.date(byAdding: .day, value: periodIndex * 14, to: anchorDate)!
        let endDate = Calendar.current.date(byAdding: .day, value: 13, to: startDate)!
        return PayPeriod(startDate: startDate, endDate: endDate, periodIndex: periodIndex)
    }

    static func for(date: Date) -> PayPeriod {
        let daysSinceAnchor = Calendar.current.dateComponents([.day], from: anchorDate, to: date).day ?? 0
        let periodIndex = daysSinceAnchor / 14
        let startDate = Calendar.current.date(byAdding: .day, value: periodIndex * 14, to: anchorDate)!
        let endDate = Calendar.current.date(byAdding: .day, value: 13, to: startDate)!
        return PayPeriod(startDate: startDate, endDate: endDate, periodIndex: periodIndex)
    }

    func next() -> PayPeriod {
        let nextStart = Calendar.current.date(byAdding: .day, value: 14, to: startDate)!
        let nextEnd = Calendar.current.date(byAdding: .day, value: 13, to: nextStart)!
        return PayPeriod(startDate: nextStart, endDate: nextEnd, periodIndex: periodIndex + 1)
    }

    func previous() -> PayPeriod {
        let prevStart = Calendar.current.date(byAdding: .day, value: -14, to: startDate)!
        let prevEnd = Calendar.current.date(byAdding: .day, value: 13, to: prevStart)!
        return PayPeriod(startDate: prevStart, endDate: prevEnd, periodIndex: periodIndex - 1)
    }

    var dateRangeFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: startDate)
        let end = formatter.string(from: endDate)
        return "\(start) – \(end)"
    }

    func contains(_ date: Date) -> Bool {
        return date >= startDate && date <= endDate
    }
}
