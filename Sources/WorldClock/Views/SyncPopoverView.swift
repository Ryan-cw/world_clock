import SwiftUI
import WorldClockKit

struct SyncPopoverView: View {
    @EnvironmentObject private var timeService: NetworkTimeService

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "clock.badge.checkmark")
                    .font(.title2)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text("联网校时")
                        .font(.headline)
                    Text(timeService.snapshot.status.label)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            LabeledContent("来源", value: timeService.snapshot.host)
            LabeledContent("最后同步", value: lastSyncText)
            LabeledContent("偏差", value: offsetText)
            LabeledContent("往返延迟", value: latencyText)

            Button {
                timeService.synchronize()
            } label: {
                Label("立即校时", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(timeService.snapshot.status == .syncing)
        }
        .padding(18)
        .frame(width: 300)
    }

    private var lastSyncText: String {
        guard let date = timeService.snapshot.lastSync else { return "尚未成功" }
        return date.formatted(date: .abbreviated, time: .standard)
    }

    private var offsetText: String {
        guard let offset = timeService.snapshot.offset else { return "—" }
        return String(format: "%+.1f ms", offset * 1_000)
    }

    private var latencyText: String {
        guard let roundTrip = timeService.snapshot.roundTrip else { return "—" }
        return String(format: "%.1f ms", roundTrip * 1_000)
    }
}
