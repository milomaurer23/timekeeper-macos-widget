import SwiftUI
import SwiftData

struct MenuBarLabel: View {
    @Query(sort: \TimeEntry.clockIn, order: .reverse) private var entries: [TimeEntry]

    private var currentOpenEntry: TimeEntry? {
        entries.first { $0.clockOut == nil }
    }

    var body: some View {
        if let openEntry = currentOpenEntry {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text("⏱ \(TimeFormat.hms(context.date.timeIntervalSince(openEntry.clockIn)))")
                    .font(.system(.caption, design: .monospaced))
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
        } else {
            Image(systemName: "clock.fill")
        }
    }
}
