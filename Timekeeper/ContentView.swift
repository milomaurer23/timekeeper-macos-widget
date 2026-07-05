import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openWindow) private var openWindow
    @Query(sort: \TimeEntry.clockIn, order: .reverse) private var entries: [TimeEntry]

    private var currentOpenEntry: TimeEntry? {
        entries.first { $0.clockOut == nil }
    }

    private var isClockedIn: Bool {
        currentOpenEntry != nil
    }

    private var todayEntries: [TimeEntry] {
        entries.filter { $0.isToday }
    }

    private var todayTotal: TimeInterval {
        todayEntries.reduce(0) { $0 + $1.duration }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Punch button
            Button(action: {
                PunchService.punch(currentOpenEntry: currentOpenEntry, context: modelContext)
            }) {
                Text(isClockedIn ? "Punch Out" : "Punch In")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(isClockedIn ? Color.red : Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .buttonStyle(.plain)

            // Status line
            HStack {
                if let openEntry = currentOpenEntry {
                    Image(systemName: "clock")
                        .foregroundColor(.green)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text("Clocked in — \(TimeFormat.hms(context.date.timeIntervalSince(openEntry.clockIn)))")
                            .font(.caption)
                            .monospacedDigit()
                    }
                } else {
                    Text("Clocked out")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }

            Divider()

            // Today's entries
            Text("Today")
                .font(.subheadline)
                .fontWeight(.semibold)

            if todayEntries.isEmpty {
                Text("No entries today")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                VStack(spacing: 8) {
                    ForEach(todayEntries, id: \.id) { entry in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(entry.clockInTime) – \(entry.clockOutTime)")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                if let note = entry.note {
                                    Text(note)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            if entry.clockOut == nil {
                                TimelineView(.periodic(from: .now, by: 1)) { context in
                                    Text(TimeFormat.hm(context.date.timeIntervalSince(entry.clockIn)))
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.blue)
                                        .monospacedDigit()
                                }
                            } else {
                                Text(entry.durationFormatted)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.blue)
                                    .monospacedDigit()
                            }
                        }
                        .padding(8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 4))
                    }
                }
            }

            // Today total
            HStack {
                Text("Today Total:")
                    .font(.caption)
                    .fontWeight(.semibold)
                Spacer()
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    Text(TimeFormat.hm(todayTotal))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                        .monospacedDigit()
                }
            }

            Divider()

            // Footer buttons
            HStack(spacing: 8) {
                Button(action: {
                    openWindow(id: "dashboard")
                }) {
                    Image(systemName: "square.grid.2x2")
                    Text("Dashboard")
                        .font(.caption)
                }
                .buttonStyle(.bordered)

                Spacer()

                Button("?") {
                    // Help
                }
                .font(.caption)
                .buttonStyle(.bordered)
            }
        }
        .padding(12)
        .frame(width: 300)
    }
}

#Preview {
    ContentView()
}
