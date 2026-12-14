import SwiftUI
import WorldClockKit

struct ContentView: View {
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService
    @EnvironmentObject private var floatingListWindow: FloatingListWindowController
    @AppStorage("WorldClock.precision") private var precisionRaw = DisplayPrecision.second.rawValue
    @AppStorage("WorldClock.uses24Hour") private var uses24Hour = true
    @State private var searchQuery = ""
    @State private var isShowingAddCity = false
    @State private var isShowingSync = false

    private var precision: DisplayPrecision {
        DisplayPrecision(rawValue: precisionRaw) ?? .second
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ClockTimelineView(
                precision: precision,
                uses24Hour: uses24Hour,
                searchQuery: searchQuery,
                onAddCity: { isShowingAddCity = true }
            )
            .environmentObject(cityStore)
            .environmentObject(timeService)
        }
        .frame(minWidth: 800, minHeight: 540)
        .background(.regularMaterial)
        .sheet(isPresented: $isShowingAddCity) {
            AddCityView()
                .environmentObject(cityStore)
                .environmentObject(timeService)
        }
        .popover(isPresented: $isShowingSync, arrowEdge: .top) {
            SyncPopoverView()
                .environmentObject(timeService)
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("World Clock")
                    .font(.system(size: 17, weight: .semibold))
                Text("\(cityStore.cities.count) 个城市已添加")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 130, alignment: .leading)

            Spacer(minLength: 6)

            Picker("显示精度", selection: $precisionRaw) {
                ForEach(DisplayPrecision.allCases) { value in
                    Text(value.label).tag(value.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .frame(width: 160)
            .help("切换所有城市的显示精度")

            Spacer(minLength: 6)

            HStack(spacing: 8) {
                Button {
                    floatingListWindow.toggle(cityStore: cityStore, timeService: timeService)
                } label: {
                    Image(systemName: "list.bullet.rectangle")
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.bordered)
                .help("显示或隐藏悬浮列表 · ⌥⌘L")
                .keyboardShortcut("l", modifiers: [.command, .option])

                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("搜索城市", text: $searchQuery)
                        .textFieldStyle(.plain)
                        .accessibilityLabel("搜索城市")
                }
                .padding(.horizontal, 10)
                .frame(width: 142, height: 30)
                .background(.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
                }

                Button {
                    isShowingAddCity = true
                } label: {
                    Label("添加城市", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut("n", modifiers: [.command, .shift])

                Button {
                    isShowingSync = true
                } label: {
                    Image(systemName: syncSymbol)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.bordered)
                .help("联网校时：\(timeService.snapshot.status.label)")

                SettingsLink {
                    Image(systemName: "gearshape")
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.bordered)
                .help("设置")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.bar)
        .overlay(alignment: .bottom) {
            Rectangle().fill(.primary.opacity(0.07)).frame(height: 1)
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
    let uses24Hour: Bool
    let searchQuery: String
    let onAddCity: () -> Void
    @EnvironmentObject private var cityStore: CityStore
    @EnvironmentObject private var timeService: NetworkTimeService

    var body: some View {
        switch precision {
        case .minute, .second:
            TimelineView(.periodic(from: Date(), by: precision.refreshInterval)) { _ in
                ClockDashboard(
                    cities: cityStore.cities,
                    now: timeService.currentDate(),
                    precision: precision,
                    uses24Hour: uses24Hour,
                    searchQuery: searchQuery,
                    onAddCity: onAddCity
                )
            }
        case .millisecond:
            TimelineView(.animation(minimumInterval: precision.refreshInterval, paused: false)) { _ in
                ClockDashboard(
                    cities: cityStore.cities,
                    now: timeService.currentDate(),
                    precision: precision,
                    uses24Hour: uses24Hour,
                    searchQuery: searchQuery,
                    onAddCity: onAddCity
                )
            }
        }
    }
}

private struct ClockDashboard: View {
    @EnvironmentObject private var cityStore: CityStore
    let cities: [CityDefinition]
    let now: Date
    let precision: DisplayPrecision
    let uses24Hour: Bool
    let searchQuery: String
    let onAddCity: () -> Void

    private var filteredCities: [CityDefinition] {
        let term = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return cities }
        return cities.filter {
            $0.name.localizedCaseInsensitiveContains(term) ||
            $0.englishName.localizedCaseInsensitiveContains(term) ||
            $0.country.localizedCaseInsensitiveContains(term)
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            TimezoneRibbon(cities: cities, now: now)

            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                    ForEach(filteredCities) { city in
                        CityCardView(
                            city: city,
                            now: now,
                            precision: precision,
                            uses24Hour: uses24Hour,
                            canMoveUp: cities.first?.id != city.id,
                            canMoveDown: cities.last?.id != city.id,
                            onMoveUp: { cityStore.move(city, by: -1) },
                            onMoveDown: { cityStore.move(city, by: 1) }
                        ) {
                            cityStore.remove(city)
                        }
                        .contentShape(Rectangle())
                        .draggable(city.id)
                        .dropDestination(for: String.self) { items, _ in
                            guard let sourceID = items.first else { return false }
                            cityStore.move(cityID: sourceID, before: city.id)
                            return true
                        }
                    }

                    AddCityTile(action: onAddCity)
                }
                .padding(.bottom, 18)
                .overlay {
                    if !searchQuery.isEmpty && filteredCities.isEmpty {
                        ContentUnavailableView("没有匹配城市", systemImage: "magnifyingglass", description: Text("换一个名称再试试"))
                    }
                }
            }
            .scrollIndicators(.automatic)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }
}

private struct TimezoneRibbon: View {
    let cities: [CityDefinition]
    let now: Date

    private var stops: [TimezoneStop] {
        let grouped = Dictionary(grouping: cities) { $0.timeZone.secondsFromGMT(for: now) }
        let exactStops = grouped.map { offset, cities in
            TimezoneStop(offset: offset, offsets: [offset], names: cities.map(\.name))
        }.sorted { $0.offset < $1.offset }

        var clusters: [[TimezoneStop]] = []
        for stop in exactStops {
            if let lastIndex = clusters.indices.last,
               stop.offset - (clusters[lastIndex].last?.offset ?? stop.offset) <= 5_400 {
                clusters[lastIndex].append(stop)
            } else {
                clusters.append([stop])
            }
        }

        return clusters.map { cluster in
            let offsets = cluster.flatMap(\.offsets)
            return TimezoneStop(
                offset: offsets.reduce(0, +) / offsets.count,
                offsets: offsets,
                names: cluster.flatMap(\.names)
            )
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(.thinMaterial)

                Capsule()
                    .fill(LinearGradient(
                        stops: gradientStops,
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .frame(height: 6)
                    .padding(.horizontal, 10)
                    .position(x: geometry.size.width / 2, y: 47)

                HStack(spacing: 0) {
                    ForEach(0..<25, id: \.self) { hour in
                        Rectangle()
                            .fill(.primary.opacity(hour.isMultiple(of: 6) ? 0.3 : 0.13))
                            .frame(width: 1, height: hour.isMultiple(of: 6) ? 9 : 4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, 10)
                .position(x: geometry.size.width / 2, y: 47)

                ForEach(stops) { stop in
                    let ratio = CGFloat(Double(stop.offset) / 86_400 + 0.5)
                    let x = min(max(ratio * geometry.size.width, 58), geometry.size.width - 58)

                    VStack(spacing: 4) {
                        Text(stop.names.joined(separator: " · "))
                            .font(.system(size: 10, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(stop.utcLabel)
                            .font(.system(size: 9, weight: .medium, design: .rounded).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: 112)
                    .position(x: x, y: 19)

                    Circle()
                        .fill(Color.white.opacity(0.94))
                        .frame(width: 8, height: 8)
                        .overlay(Circle().strokeBorder(Color.black.opacity(0.28), lineWidth: 1))
                        .position(x: x, y: 47)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
            }
        }
        .frame(height: 62)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("已添加城市的全球时区分布")
    }

    private var gradientStops: [Gradient.Stop] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let components = calendar.dateComponents([.hour, .minute], from: now)
        let utcHour = Double(components.hour ?? 0) + Double(components.minute ?? 0) / 60

        return (0...48).map { index in
            let offset = -12 + Double(index) / 2
            let localHour = (utcHour + offset).truncatingRemainder(dividingBy: 24)
            return Gradient.Stop(
                color: color(for: localHour),
                location: Double(index) / 48
            )
        }
    }

    private func color(for hour: Double) -> Color {
        switch hour {
        case 6..<9: Color(red: 0.90, green: 0.48, blue: 0.38)
        case 9..<16: Color(red: 0.98, green: 0.77, blue: 0.34)
        case 16..<19: Color(red: 0.91, green: 0.48, blue: 0.37)
        default: Color(red: 0.20, green: 0.22, blue: 0.47)
        }
    }
}

private struct TimezoneStop: Identifiable {
    let offset: Int
    let offsets: [Int]
    let names: [String]
    var id: Int { offset }

    var utcLabel: String {
        let values = offsets.map { offset in
            let zone = TimeZone(secondsFromGMT: offset) ?? TimeZone(secondsFromGMT: 0)!
            return TimeFormatter.utcOffsetString(for: .now, in: zone).replacingOccurrences(of: "UTC", with: "")
        }
        return "UTC" + values.joined(separator: " / ")
    }
}

private struct AddCityTile: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.tint)
                    .frame(width: 38, height: 38)
                    .background(.tint.opacity(0.12), in: Circle())
                Text("添加城市")
                    .font(.subheadline.weight(.semibold))
                Text("搜索全球主要城市")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 138)
            .background(.primary.opacity(0.025), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(.primary.opacity(0.16), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("添加城市")
    }
}
