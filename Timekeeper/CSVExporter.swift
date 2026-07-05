import Foundation

struct CSVExporter {
    static func export(entries: [TimeEntry]) -> String {
        var csv = "Date,Clock In,Clock Out,Duration (Hours),Notes\n"

        let sortedEntries = entries.sorted { $0.clockIn > $1.clockIn }

        for entry in sortedEntries {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let date = dateFormatter.string(from: entry.clockIn)

            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "HH:mm:ss"
            let clockIn = timeFormatter.string(from: entry.clockIn)
            let clockOut = entry.clockOut.map { timeFormatter.string(from: $0) } ?? ""

            let hours = String(format: "%.2f", entry.duration / 3600.0)
            let notes = (entry.note ?? "").replacingOccurrences(of: "\"", with: "\"\"")

            csv += "\(date),\(clockIn),\(clockOut),\(hours),\"\(notes)\"\n"
        }

        return csv
    }
}
