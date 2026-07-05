import Foundation
import SwiftData

@Model
final class TimeEntry {
    var id: UUID
    var clockIn: Date
    var clockOut: Date?
    var note: String?

    init(clockIn: Date, clockOut: Date? = nil, note: String? = nil) {
        self.id = UUID()
        self.clockIn = clockIn
        self.clockOut = clockOut
        self.note = note
    }

    var duration: TimeInterval {
        (clockOut ?? .now).timeIntervalSince(clockIn)
    }

    var durationFormatted: String {
        TimeFormat.hm(duration)
    }

    var clockInTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: clockIn)
    }

    var clockOutTime: String {
        guard let clockOut else { return "—" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: clockOut)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(clockIn)
    }
}
