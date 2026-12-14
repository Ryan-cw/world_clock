import AppKit
import SwiftUI
import WorldClockKit

@main
struct WorldClockApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var cityStore = CityStore()
    @StateObject private var timeService = NetworkTimeService()
    @StateObject private var floatingListWindow = FloatingListWindowController()
    @AppStorage("WorldClock.appearance") private var appearanceRaw = AppearanceMode.system.rawValue

    var body: some Scene {
        WindowGroup("World Clock", id: "main") {
            ContentView()
                .environmentObject(cityStore)
                .environmentObject(timeService)
                .environmentObject(floatingListWindow)
                .preferredColorScheme(colorScheme)
        }
        .defaultSize(width: 1024, height: 700)
        .windowResizability(.contentMinSize)

        Settings {
            SettingsView()
                .environmentObject(timeService)
                .preferredColorScheme(colorScheme)
        }
    }

    private var colorScheme: ColorScheme? {
        switch AppearanceMode(rawValue: appearanceRaw) ?? .system {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }
}

@MainActor
final class FloatingListWindowController: NSObject, ObservableObject {
    private var panel: NSPanel?

    func toggle(cityStore: CityStore, timeService: NetworkTimeService) {
        if let panel, panel.isVisible {
            panel.orderOut(nil)
        } else {
            show(cityStore: cityStore, timeService: timeService)
        }
    }

    func show(cityStore: CityStore, timeService: NetworkTimeService) {
        if let panel {
            panel.makeKeyAndOrderFront(nil)
            return
        }

        let rootView = FloatingListView()
            .environmentObject(cityStore)
            .environmentObject(timeService)
        let panel = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 520),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        panel.title = "World Clock"
        panel.titlebarAppearsTransparent = true
        panel.contentView = NSHostingView(rootView: rootView)
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = false
        panel.collectionBehavior = [.fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.minSize = NSSize(width: 320, height: 400)
        panel.maxSize = NSSize(width: 460, height: 720)
        panel.isReleasedWhenClosed = false
        panel.center()
        self.panel = panel
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)
        panel.orderFrontRegardless()
    }
}

private final class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
