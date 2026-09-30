import Foundation
import SwiftUI
import WorldClockKit

struct ContentView: View {
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService
    @EnvironmentObject private var floatingListWindow: FloatingListWindowController
    @AppStorage("WorldClock.precision") private var precisionRaw = DisplayPrecision.second.rawValue
    @State private var isShowingAddCity = false
    @State private var isShowingSync = false

    private var precision: DisplayPrecision {
        DisplayPrecision(rawValue: precisionRaw) ?? .second
    }

    var body: some View {
        ClockTimelineView(precision: precision)
            .environmentObject(cityStore)
            .environmentObject(timeService)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("显示精度", selection: $precisionRaw) {
                        ForEach(DisplayPrecision.allCases) { value in
                            Text(value.label).tag(value.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 180)
                    .help("切换所有城市的显示精度")
                }

                ToolbarItemGroup(placement: .primaryAction) {
                    Button {
                        floatingListWindow.toggle(cityStore: cityStore, timeService: timeService)
                    } label: {
                        Label("极简列表", systemImage: "list.bullet.rectangle")
                    }
                    .keyboardShortcut("l", modifiers: [.command, .option])
                    .help("显示或隐藏悬浮极简列表")

                    Button {
                        isShowingAddCity = true
                    } label: {
                        Label("添加城市", systemImage: "plus")
                    }
                    .keyboardShortcut("n", modifiers: [.command, .shift])

                    Button {
                        isShowingSync = true
                    } label: {
                        Label(timeService.snapshot.status.label, systemImage: syncSymbol)
                    }
                    .help("查看联网校时状态")
                    .popover(isPresented: $isShowingSync, arrowEdge: .top) {
                        SyncPopoverView()
                            .environmentObject(timeService)
                    }

                    SettingsLink {
                        Label("设置", systemImage: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddCity) {
                AddCityView()
                    .environmentObject(cityStore)
            }
    }

    private var syncSymbol: String {
        switch timeService.snapshot.status {
        case .syncing: "arrow.triangle.2.circlepath"
        case .synced: "checkmark.circle"
        case .stale: "clock.badge.exclamationmark"
        case .offline: "wifi.slash"
        case .idle: "clock"
        }
    }
}

private struct ClockTimelineView: View {
    let precision: DisplayPrecision
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService

    var body: some View {
        switch precision {
        case .minute:
            TimelineView(.periodic(from: Date(), by: precision.refreshInterval)) { _ in
                ClockGridView(now: timeService.currentDate(), precision: precision)
            }
        case .second:
            TimelineView(.periodic(from: Date(), by: precision.refreshInterval)) { _ in
                ClockGridView(now: timeService.currentDate(), precision: precision)
            }
        case .millisecond:
            TimelineView(.animation(minimumInterval: precision.refreshInterval, paused: false)) { _ in
                ClockGridView(now: timeService.currentDate(), precision: precision)
            }
        }
    }
}

private struct ClockGridView: View {
    @EnvironmentObject private var cityStore: CityStore
    let now: Date
    let precision: DisplayPrecision
    @State private var targetedDropID: String?

    var body: some View {
        GeometryReader { _ in
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 280, maximum: 340), spacing: 12)], spacing: 12) {
                    ForEach(cityStore.cities) { city in
                        CityCardView(
                            city: city,
                            now: now,
                            precision: precision,
                            canMoveUp: cityStore.cities.first?.id != city.id,
                            canMoveDown: cityStore.cities.last?.id != city.id,
                            onMoveUp: { cityStore.move(city, by: -1) },
                            onMoveDown: { cityStore.move(city, by: 1) }
                        ) {
                            cityStore.remove(city)
                        }
                        .frame(maxWidth: 300)
                        .contentShape(Rectangle())
                        .opacity(targetedDropID == city.id ? 0.78 : 1)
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
            }
            .scrollIndicators(.automatic)
            .padding(24)
        }
    }
}
