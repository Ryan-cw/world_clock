import SwiftUI
import WorldClockKit

struct SettingsView: View {
    @AppStorage("WorldClock.appearance") private var appearanceRaw = AppearanceMode.system.rawValue

    var body: some View {
        Form {
            Section("外观") {
                Picker("显示模式", selection: $appearanceRaw) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.label).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.radioGroup)
            }

            Section("联网校时") {
                Text("World Clock 使用网络时间校准应用内显示，不会修改 Mac 的系统时间。")
                    .foregroundStyle(.secondary)
                Text("默认来源：time.google.com")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 430)
        .padding(.vertical, 8)
    }
}
