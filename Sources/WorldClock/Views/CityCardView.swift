import SwiftUI
import WorldClockKit

struct CityCardView: View {
    let city: CityDefinition
    let now: Date
    let precision: DisplayPrecision
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                Image(systemName: "line.3.horizontal")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .padding(.top, 4)
                    .help("拖动以重新排序")

                VStack(alignment: .leading, spacing: 4) {
                    Text(city.name)
                        .font(.title3.weight(.semibold))
                    Text("\(city.country) · \(TimeFormatter.offsetString(for: now, in: city.timeZone))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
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
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .menuIndicator(.hidden)
                .opacity(isHovering || city.id == "local" ? 1 : 0.45)
                .accessibilityLabel("城市操作")
            }

            Text(TimeFormatter.clockString(for: now, in: city.timeZone, precision: precision))
                .font(.system(size: 36, weight: .medium, design: .rounded).monospacedDigit())
                .contentTransition(.numericText())
                .accessibilityLabel("\(city.name)，当前时间 \(TimeFormatter.clockString(for: now, in: city.timeZone, precision: precision))")

            HStack(spacing: 8) {
                Image(systemName: dayIcon)
                    .foregroundStyle(.secondary)
                Text(TimeFormatter.dateString(for: now, in: city.timeZone))
            }
            .font(.subheadline)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(.quaternary, lineWidth: 1)
        }
        .onHover { isHovering = $0 }
        .accessibilityHint("拖动以重新排序，也可使用城市操作中的上移或下移")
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

    private var dayIcon: String {
        let hour = Calendar.current.component(.hour, from: now)
        return (6..<18).contains(hour) ? "sun.max" : "moon.stars"
    }
}
