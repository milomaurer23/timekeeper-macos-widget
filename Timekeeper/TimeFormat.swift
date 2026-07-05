import Foundation

enum TimeFormat {
    /// "H:MM:SS" — used for live elapsed-time displays.
    static func hms(_ interval: TimeInterval) -> String {
        let total = Int(interval)
        return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }

    /// "H:MM" — used for completed durations and totals.
    static func hm(_ interval: TimeInterval) -> String {
        let total = Int(interval)
        return String(format: "%d:%02d", total / 3600, (total % 3600) / 60)
    }
}
