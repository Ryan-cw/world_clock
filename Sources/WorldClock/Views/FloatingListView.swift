import AppKit
import SwiftUI
import WorldClockKit

struct FloatingListView: View {
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService
    @AppStorage("WorldClock.precision") private var precisionRaw = DisplayPrecision.second.rawValue
    @AppStorage("WorldClock.appearance") private var appearanceRaw = AppearanceMode.system.rawValue
    @State private var isShowingAddCity = false

    private var precision: DisplayPrecision {
        DisplayPrecision(rawValue: precisionRaw) ?? .second
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Picker("显示精度", selection: $precisionRaw) {
                    ForEach(DisplayPrecision.allCases) { value in
                        Text(value.label).tag(value.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 142)

                Spacer(minLength: 4)

                Button {
                    isShowingAddCity = true
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.bordered)
                .help("添加城市")

                SettingsLink {
                    Image(systemName: "gearshape")
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.bordered)
                .help("设置")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)

            Divider()

            FloatingListTimeline(precision: precision)
                .environmentObject(cityStore)
                .environmentObject(timeService)

            Divider()

            HStack {
                Button {
                    isShowingAddCity = true
                } label: {
                    Label("添加城市", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Spacer()

                Button {
                    openMainWindow()
                } label: {
                    Label("完整窗口", systemImage: "rectangle.on.rectangle")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
                .controlSize(.small)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
        }
        .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .preferredColorScheme(colorScheme)
        .frame(minWidth: 320, idealWidth: 360, maxWidth: 460, minHeight: 400, idealHeight: 520, maxHeight: 720)
        .sheet(isPresented: $isShowingAddCity) {
            AddCityView()
                .environmentObject(cityStore)
                .environmentObject(timeService)
        }
    }

    private var colorScheme: ColorScheme? {
        switch AppearanceMode(rawValue: appearanceRaw) ?? .system {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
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

private struct FloatingListTimeline: View {
    let precision: DisplayPrecision
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService
    @AppStorage("WorldClock.uses24Hour") private var uses24Hour = true

    var body: some View {
        switch precision {
        case .minute, .second:
            TimelineView(.periodic(from: Date(), by: precision.refreshInterval)) { _ in
                FloatingListContent(
                    cities: cityStore.cities,
                    now: timeService.currentDate(),
                    precision: precision,
                    uses24Hour: uses24Hour
                )
                .environmentObject(cityStore)
                .environmentObject(timeService)
            }
        case .millisecond:
            TimelineView(.animation(minimumInterval: precision.refreshInterval, paused: false)) { _ in
                FloatingListContent(
                    cities: cityStore.cities,
                    now: timeService.currentDate(),
                    precision: precision,
                    uses24Hour: uses24Hour
                )
                .environmentObject(cityStore)
                .environmentObject(timeService)
            }
        }
    }
}

private struct FloatingListContent: View {
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var cityStore: CityStore
    @State private var targetedDropID: String?
    let cities: [CityDefinition]
    let now: Date
    let precision: DisplayPrecision
    let uses24Hour: Bool

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 2) {
                ForEach(cities) { city in
                    FloatingCityRow(
                        city: city,
                        now: now,
                        precision: precision,
                        uses24Hour: uses24Hour,
                        canMoveUp: cities.first?.id != city.id,
                        canMoveDown: cities.last?.id != city.id,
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
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
        }
        .scrollIndicators(.hidden)
        .accessibilityHint("点击城市信息打开完整窗口，拖动城市重新排序")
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
    let uses24Hour: Bool
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onOpenMain: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "line.3.horizontal")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
                .frame(width: 12)
                .help("拖动以重新排序")

            CityFlagView(city: city)
                .font(.system(size: 14))

            VStack(alignment: .leading, spacing: 2) {
                Text(city.name)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
                Text("\(city.country) · \(TimeFormatter.offsetString(for: now, in: city.timeZone))")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(minWidth: 70, maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpenMain)

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 1) {
                Text(TimeFormatter.clockString(for: now, in: city.timeZone, precision: precision, uses24Hour: uses24Hour))
                    .font(.system(size: 14, weight: .semibold, design: .rounded).monospacedDigit())
                    .contentTransition(.numericText())
                HStack(spacing: 4) {
                    Text(TimeFormatter.dateString(for: now, in: city.timeZone))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    CityDaypartBadge(date: now, timeZone: city.timeZone, compact: true)
                }
                .font(.system(size: 9))
                .foregroundStyle(.secondary)
            }
            .frame(width: 112, alignment: .trailing)
            .contentShape(Rectangle())
            .onTapGesture(perform: onOpenMain)

            Menu { moveAndDeleteActions } label: {
                Image(systemName: "ellipsis")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 22, height: 24)
            }
            .menuIndicator(.hidden)
            .opacity(isHovering || city.id == "local" ? 1 : 0.55)
            .accessibilityLabel("城市操作")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(isHovering ? Color.primary.opacity(0.08) : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .onHover { isHovering = $0 }
        .contextMenu { moveAndDeleteActions }
    }

    @ViewBuilder
    private var moveAndDeleteActions: some View {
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
