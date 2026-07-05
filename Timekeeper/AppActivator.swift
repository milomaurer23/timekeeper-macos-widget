import AppKit

enum AppActivator {
    static func activateForWindow() {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    static func returnToAccessory() {
        NSApp.setActivationPolicy(.accessory)
    }
}
