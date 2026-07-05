import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) var modelContext
    @Query(sort: \TimeEntry.clockIn, order: .reverse) private var allEntries: [TimeEntry]
    @State private var selectedPeriod: PayPeriod = .current()
    @State private var showImportDialog = false
    @State private var showExportDialog = false

    var periodEntries: [TimeEntry] {
        allEntries.filter { entry in
            selectedPeriod.contains(entry.clockIn)
        }
    }

    var periodTotal: TimeInterval {
        periodEntries.reduce(0) { $0 + $1.duration }
    }

    /// Entries grouped by calendar day, newest day first, shifts within a day in chronological order.
    var groupedByDay: [(date: Date, entries: [TimeEntry], dailyTotal: TimeInterval)] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: periodEntries) { entry in
            calendar.startOfDay(for: entry.clockIn)
        }
        return groups.map { (date, entries) in
            let sorted = entries.sorted { $0.clockIn < $1.clockIn }
            let total = sorted.reduce(0) { $0 + $1.duration }
            return (date: date, entries: sorted, dailyTotal: total)
        }
        .sorted { $0.date > $1.date }
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("Timekeeper Dashboard")
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
            }

            // Pay Period Navigation
            HStack(spacing: 12) {
                Button(action: {
                    selectedPeriod = selectedPeriod.previous()
                }) {
                    Image(systemName: "chevron.left")
                }

                VStack(alignment: .center, spacing: 4) {
                    Text("Pay Period")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(selectedPeriod.dateRangeFormatted)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)

                Button(action: {
                    selectedPeriod = selectedPeriod.next()
                }) {
                    Image(systemName: "chevron.right")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)

            // Period Summary
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Hours")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(TimeFormat.hm(periodTotal))
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Entries")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(periodEntries.count)")
                        .font(.title3)
                        .fontWeight(.bold)
                }
            }
            .padding(12)
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)

            // Entries Table (CalTime-style: Date / In / Out / Shift / Daily / Period)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    Text("Date")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(width: 80, alignment: .leading)
                    Text("In")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(width: 70, alignment: .leading)
                    Text("Out")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(width: 70, alignment: .leading)
                    Text("Shift")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(width: 50, alignment: .trailing)
                    Text("Daily")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(width: 60, alignment: .trailing)
                    Spacer()
                    Text("Period: \(periodTotalFormatted)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.controlBackgroundColor))

                ScrollView {
                    VStack(spacing: 0) {
                        if groupedByDay.isEmpty {
                            Text("No entries in this period")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(20)
                        } else {
                            ForEach(groupedByDay, id: \.date) { day in
                                ForEach(Array(day.entries.enumerated()), id: \.element.id) { index, entry in
                                    HStack(spacing: 12) {
                                        // Date label only on the first shift of the day
                                        let dateFormatter = DateFormatter()
                                        dateFormatter.dateFormat = "EEE M/d"
                                        Text(index == 0 ? dateFormatter.string(from: day.date) : "")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                            .frame(width: 80, alignment: .leading)

                                        Text(entry.clockInTime)
                                            .font(.caption)
                                            .frame(width: 70, alignment: .leading)

                                        Text(entry.clockOutTime)
                                            .font(.caption)
                                            .frame(width: 70, alignment: .leading)

                                        Text(entry.durationFormatted)
                                            .font(.caption)
                                            .frame(width: 50, alignment: .trailing)

                                        // Daily total only on the first shift of the day
                                        Text(index == 0 ? TimeFormat.hm(day.dailyTotal) : "")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.blue)
                                            .frame(width: 60, alignment: .trailing)

                                        Spacer()

                                        Button(action: {
                                            modelContext.delete(entry)
                                            try? modelContext.save()
                                        }) {
                                            Image(systemName: "xmark")
                                                .font(.caption2)
                                                .foregroundColor(.red)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color(.controlBackgroundColor).opacity(0.5))
                                }

                                Divider()
                                    .padding(.horizontal, 12)
                            }
                        }
                    }
                }
            }
            .background(Color(.controlBackgroundColor))
            .cornerRadius(8)

            // Import/Export Buttons
            HStack(spacing: 12) {
                Button(action: {
                    showImportDialog = true
                }) {
                    Image(systemName: "arrow.down.doc")
                    Text("Import CSV")
                }
                .buttonStyle(.bordered)

                Button(action: {
                    exportToCSV()
                }) {
                    Image(systemName: "arrow.up.doc")
                    Text("Export CSV")
                }
                .buttonStyle(.bordered)

                Spacer()
            }

            Spacer()
        }
        .padding(16)
        .frame(minWidth: 700, minHeight: 500)
        .fileImporter(
            isPresented: $showImportDialog,
            allowedContentTypes: [.plainText, .commaSeparatedText],
            onCompletion: { result in
                if case .success(let url) = result {
                    importCSV(from: url)
                }
            }
        )
        .onAppear {
            AppActivator.activateForWindow()
        }
        .onDisappear {
            AppActivator.returnToAccessory()
        }
    }

    private var periodTotalFormatted: String {
        TimeFormat.hm(periodTotal)
    }

    private func exportToCSV() {
        let csv = CSVExporter.export(entries: allEntries)
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [.commaSeparatedText]
        savePanel.nameFieldStringValue = "timekeeper_export.csv"

        savePanel.begin { result in
            if result == .OK, let url = savePanel.url {
                try? csv.write(to: url, atomically: true, encoding: .utf8)
            }
        }
    }

    private func importCSV(from url: URL) {
        guard let csvContent = try? String(contentsOf: url, encoding: .utf8) else { return }
        let result = CSVImporter.import(csvContent, to: modelContext)

        let alert = NSAlert()
        alert.messageText = "Import Complete"
        alert.informativeText = "Imported \(result.imported) entries.\(result.errors.isEmpty ? "" : " \(result.errors.count) errors.")"
        alert.runModal()
    }
}

#Preview {
    DashboardView()
}
