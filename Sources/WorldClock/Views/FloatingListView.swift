import AppKit
import SwiftUI
import WorldClockKit

struct FloatingListView: View {
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService
    @AppStorage("WorldClock.precision") private var precisionRaw = DisplayPrecision.second.rawValue
    @AppStorage("WorldClock.appearance") private var appearanceRaw = AppearanceMode.system.rawValue

    private var precision: DisplayPrecision {
        DisplayPrecision(rawValue: precisionRaw) ?? .second
    }

    var body: some View {
        FloatingListTimeline(precision: precision)
            .environmentObject(cityStore)
            .environmentObject(timeService)
            .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(alignment: .top) {
                WindowDragRegion()
                    .frame(height: 12)
                    .accessibilityHidden(true)
            }
            .preferredColorScheme(colorScheme)
            .frame(minWidth: 300, idealWidth: 360, maxWidth: 500, minHeight: 160, idealHeight: 320, maxHeight: 700)
    }

    private var colorScheme: ColorScheme? {
        switch AppearanceMode(rawValue: appearanceRaw) ?? .system {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

private struct FloatingListTimeline: View {
    let precision: DisplayPrecision
    @EnvironmentObject private var timeService: NetworkTimeService

    var body: some View {
        switch precision {
        case .minute, .second:
            TimelineView(.periodic(from: Date(), by: precision.refreshInterval)) { _ in
                FloatingListContent(now: timeService.currentDate(), precision: precision)
            }
        case .millisecond:
            TimelineView(.animation(minimumInterval: precision.refreshInterval, paused: false)) { _ in
                FloatingListContent(now: timeService.currentDate(), precision: precision)
            }
        }
    }
}

private struct FloatingListContent: View {
    @EnvironmentObject private var cityStore: CityStore
    @Environment(\.openWindow) private var openWindow
    let now: Date
    let precision: DisplayPrecision
    @State private var targetedDropID: String?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(cityStore.cities) { city in
                    FloatingCityRow(
                        city: city,
                        now: now,
                        precision: precision,
                        canMoveUp: cityStore.cities.first?.id != city.id,
                        canMoveDown: cityStore.cities.last?.id != city.id,
                        onMoveUp: { cityStore.move(city, by: -1) },
                        onMoveDown: { cityStore.move(city, by: 1) },
                        onOpenMain: openMainWindow
                    ) {
                        cityStore.remove(city)
                    }
                    .contentShape(Rectangle())
                    .opacity(targetedDropID == city.id ? 0.72 : 1)
                    .draggable(city.id)
                    .dropDestination(for: String.self) { items, _ in
                        guard let sourceID = items.first else { return false }
                        cityStore.move(cityID: sourceID, before: city.id)
                        targetedDropID = nil
                        return true
                    } isTargeted: { isTargeted in
                        if isTargeted {
                            targetedDropID = city.id
                        } else if targetedDropID == city.id {
                            targetedDropID = nil
                        }
                    }
                }
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
        }
        .scrollIndicators(.automatic)
        .onTapGesture(perform: openMainWindow)
        .accessibilityHint("点击打开完整窗口")
    }

    private func openMainWindow() {
        let panel = NSApp.keyWindow as? NSPanel
        panel?.orderOut(nil)

        if let mainWindow = NSApp.windows.first(where: {
            $0 !== panel && $0.identifier?.rawValue.hasPrefix("main-AppWindow") == true
        }) {
            mainWindow.makeKeyAndOrderFront(nil)
        } else {
            openWindow(id: "main")
        }
    }
}

private struct FloatingCityRow: View {
    let city: CityDefinition
    let now: Date
    let precision: DisplayPrecision
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onOpenMain: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)

            VStack(alignment: .leading, spacing: 1) {
                Text(city.name)
                    .font(.subheadline.weight(.semibold))
                Text("\(city.country) · \(TimeFormatter.dateString(for: now, in: city.timeZone))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpenMain)
            .accessibilityHint("点击打开完整窗口")

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 1) {
                Text(TimeFormatter.clockString(for: now, in: city.timeZone, precision: precision))
                    .font(.system(.subheadline, design: .rounded).weight(.medium).monospacedDigit())
                Text(TimeFormatter.offsetString(for: now, in: city.timeZone))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpenMain)
            .accessibilityHint("点击打开完整窗口")

            Menu {
                Button("上移", systemImage: "arrow.up", action: onMoveUp)
                    .disabled(!canMoveUp)
                Button("下移", systemImage: "arrow.down", action: onMoveDown)
                    .disabled(!canMoveDown)
                Divider()
                if city.id != "local" {
                    Button("移除城市", role: .destructive, action: onDelete)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 22, height: 22)
            }
            .menuIndicator(.hidden)
            .opacity(isHovering || city.id == "local" ? 1 : 0.45)
            .accessibilityLabel("城市操作")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(isHovering ? Color.primary.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onHover { isHovering = $0 }
        .contextMenu {
            Button("上移", systemImage: "arrow.up", action: onMoveUp)
                .disabled(!canMoveUp)
            Button("下移", systemImage: "arrow.down", action: onMoveDown)
                .disabled(!canMoveDown)
            Divider()
            if city.id != "local" {
                Button("移除城市", role: .destructive, action: onDelete)
            }
        }
    }
}

private struct WindowDragRegion: NSViewRepresentable {
    func makeNSView(context: Context) -> WindowDragRegionView {
        WindowDragRegionView()
    }

    func updateNSView(_ nsView: WindowDragRegionView, context: Context) {}
}

private final class WindowDragRegionView: NSView {
    override func mouseDown(with event: NSEvent) {
        window?.makeKeyAndOrderFront(nil)
        window?.performDrag(with: event)
    }
}
