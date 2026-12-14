import SwiftUI
import WorldClockKit

struct CityCardView: View {
    let city: CityDefinition
    let now: Date
    let precision: DisplayPrecision
    let uses24Hour: Bool
    let canMoveUp: Bool
    let canMoveDown: Bool
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onDelete: () -> Void
    @State private var isHovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 9) {
                Image(systemName: "line.3.horizontal")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .help("拖动卡片以重新排序")

                CityFlagView(city: city)

                VStack(alignment: .leading, spacing: 3) {
                    Text(city.name)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                    Text("\(city.country) · \(TimeFormatter.offsetString(for: now, in: city.timeZone))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                cityMenu
            }

            Text(TimeFormatter.clockString(for: now, in: city.timeZone, precision: precision, uses24Hour: uses24Hour))
                .font(.system(size: 35, weight: .medium, design: .rounded).monospacedDigit())
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityLabel("\(city.name)，当前时间 \(TimeFormatter.clockString(for: now, in: city.timeZone, precision: precision, uses24Hour: uses24Hour))")

            SolarArcView(city: city, date: now)

            HStack(spacing: 7) {
                Image(systemName: "calendar")
                    .foregroundStyle(.secondary)
                Text(TimeFormatter.dateString(for: now, in: city.timeZone))
                    .lineLimit(1)
                Spacer(minLength: 4)
                CityDaypartBadge(date: now, timeZone: city.timeZone, compact: true)
                Text(TimeFormatter.utcOffsetString(for: now, in: city.timeZone))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .font(.system(size: 11, weight: .medium))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(.primary.opacity(isHovering ? 0.16 : 0.08), lineWidth: 1)
        }
        .onHover { isHovering = $0 }
        .accessibilityHint("拖动卡片重新排序，也可使用城市操作中的上移或下移")
        .contextMenu { moveAndDeleteActions }
    }

    private var cityMenu: some View {
        Menu { moveAndDeleteActions } label: {
            Image(systemName: "ellipsis")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 26, height: 26)
                .background(.primary.opacity(0.06), in: Circle())
        }
        .menuIndicator(.hidden)
        .opacity(isHovering || city.id == "local" ? 1 : 0.6)
        .accessibilityLabel("城市操作")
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
