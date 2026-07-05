import Foundation
import SwiftData

struct CSVImporter {
    static func `import`(_ csvContent: String, to context: ModelContext) -> (imported: Int, errors: [String]) {
        let lines = csvContent.components(separatedBy: .newlines).filter { !$0.isEmpty }
        var imported = 0
        var errors: [String] = []

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm:ss"

        for (index, line) in lines.enumerated() {
            if index == 0 { continue } // skip header

            let parts = parseCSVLine(line)
            guard parts.count >= 3 else {
                errors.append("Line \(index + 1): Invalid format")
                continue
            }

            guard let date = dateFormatter.date(from: parts[0]),
                  let clockIn = parseDateTime(date: parts[0], time: parts[1], with: timeFormatter) else {
                errors.append("Line \(index + 1): Invalid date/time")
                continue
            }

            let clockOut = parts.count > 2 && !parts[2].isEmpty
                ? parseDateTime(date: parts[0], time: parts[2], with: timeFormatter)
                : nil

            let note = parts.count > 4 ? parts[4] : nil

            let entry = TimeEntry(clockIn: clockIn, clockOut: clockOut, note: note)
            context.insert(entry)
            imported += 1
        }

        try? context.save()
        return (imported, errors)
    }

    private static func parseCSVLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false

        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == "," && !inQuotes {
                result.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            } else {
                current.append(char)
            }
        }

        result.append(current.trimmingCharacters(in: .whitespaces))
        return result
    }

    private static func parseDateTime(date: String, time: String, with formatter: DateFormatter) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return dateFormatter.date(from: "\(date) \(time)")
    }
}
