import SwiftUI
import SwiftData

@main
struct TimeKeeperApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(for: TimeEntry.self)
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .modelContainer(modelContainer)
        } label: {
            MenuBarLabel()
                .modelContainer(modelContainer)
        }

        Window("Timekeeper Dashboard", id: "dashboard") {
            DashboardView()
                .modelContainer(modelContainer)
        }
    }
}
