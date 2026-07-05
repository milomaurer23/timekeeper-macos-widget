import Foundation
import SwiftData

enum PunchService {
    static func punch(currentOpenEntry: TimeEntry?, context: ModelContext) {
        if let open = currentOpenEntry {
            open.clockOut = .now
        } else {
            context.insert(TimeEntry(clockIn: .now))
        }
        try? context.save()
    }
}
