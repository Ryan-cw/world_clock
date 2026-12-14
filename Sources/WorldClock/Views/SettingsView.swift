import SwiftUI
import WorldClockKit

struct SettingsView: View {
    @EnvironmentObject private var timeService: NetworkTimeService
    @AppStorage("WorldClock.appearance") private var appearanceRaw = AppearanceMode.system.rawValue
    @AppStorage("WorldClock.precision") private var precisionRaw = DisplayPrecision.second.rawValue
    @AppStorage("WorldClock.uses24Hour") private var uses24Hour = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("外观", subtitle: "选择 World Clock 的显示方式")
                    HStack(spacing: 10) {
                        ForEach(AppearanceMode.allCases) { mode in
                            AppearanceOptionCard(mode: mode, isSelected: appearanceRaw == mode.rawValue) {
                                appearanceRaw = mode.rawValue
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("联网校时", subtitle: "仅校准应用内时间，不会修改 Mac 系统时间")

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(syncColor)
                                .frame(width: 8, height: 8)
                            Text(syncLabel)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text(timeService.snapshot.host)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }

                        Text("自动每 30 分钟校准一次。网络不可用时继续使用最近一次校准时间。")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("校准来源")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(timeService.snapshot.host)
                                    .font(.subheadline)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text("最后校准")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(lastSyncText)
                                    .font(.subheadline)
                            }
                        }
                        .padding(.top, 2)

                        Button {
                            timeService.synchronize()
                        } label: {
                            Label("立即校准", systemImage: "arrow.clockwise")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(timeService.snapshot.status == .syncing)
                    }
                    .padding(14)
                    .background(.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("时间显示", subtitle: "全局使用同一精度，城市时间自动适配当地时区")
                    VStack(spacing: 0) {
                        HStack {
                            Label("显示精度", systemImage: "timer")
                            Spacer()
                            Picker("显示精度", selection: $precisionRaw) {
                                ForEach(DisplayPrecision.allCases) { precision in
                                    Text(precision.label).tag(precision.rawValue)
                                }
                            }
                            .pickerStyle(.segmented)
                            .frame(width: 186)
                            .labelsHidden()
                        }
                        .padding(.vertical, 10)

                        Divider()

                        Toggle(isOn: $uses24Hour) {
                            Label("24 小时制", systemImage: "clock")
                        }
                        .toggleStyle(.switch)
                        .padding(.vertical, 10)
                    }
                    .padding(.horizontal, 14)
                    .background(.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
                    }
                }
            }
            .padding(20)
        }
        .frame(width: 560, height: 560)
    }

    private func sectionHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var syncColor: Color {
        switch timeService.snapshot.status {
        case .synced: .green
        case .syncing: .orange
        case .stale, .offline: .orange
        case .idle: .secondary
        }
    }

    private var syncLabel: String {
        timeService.snapshot.status == .synced ? "已连接" : timeService.snapshot.status.label
    }

    private var lastSyncText: String {
        guard let date = timeService.snapshot.lastSync else { return "尚未成功" }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

private struct AppearanceOptionCard: View {
    let mode: AppearanceMode
    let isSelected: Bool
    let action: () -> Void

    private var icon: String {
        switch mode {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max.fill"
        case .dark: "moon.stars.fill"
        }
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 9) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(previewBackground)
                    VStack(alignment: .leading, spacing: 5) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(previewForeground.opacity(0.85))
                            .frame(width: 34, height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(previewForeground.opacity(0.3))
                            .frame(width: 53, height: 3)
                        Spacer(minLength: 2)
                        HStack(spacing: 4) {
                            ForEach(0..<3) { _ in
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(previewForeground.opacity(0.14))
                                    .frame(height: 14)
                            }
                        }
                    }
                    .padding(8)
                }
                .frame(height: 60)

                HStack(spacing: 5) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : icon)
                        .font(.caption)
                    Text(mode.label + "模式")
                        .font(.caption.weight(.medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .foregroundStyle(isSelected ? Color.accentColor : Color.primary)
            }
            .padding(9)
            .frame(maxWidth: .infinity)
            .background(.primary.opacity(isSelected ? 0.055 : 0.025), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var previewBackground: Color {
        switch mode {
        case .system: Color(nsColor: .windowBackgroundColor)
        case .light: Color.white
        case .dark: Color(red: 0.12, green: 0.13, blue: 0.16)
        }
    }

    private var previewForeground: Color {
        mode == .light ? Color.black : Color.white
    }
}
