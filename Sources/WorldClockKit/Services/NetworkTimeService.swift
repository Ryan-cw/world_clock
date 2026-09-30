import Combine
import Foundation
import Network

@MainActor
public final class NetworkTimeService: ObservableObject {
    @Published public private(set) var snapshot = SyncSnapshot()

    private let host = "time.google.com"
    private var timer: Timer?
    private var pathMonitor: NWPathMonitor?
    private var isSyncing = false
    private var samples: [NTPSample] = []
    private var anchorDate = Date()
    private var anchorUptime = ProcessInfo.processInfo.systemUptime

    public init() {
        timer = Timer.scheduledTimer(withTimeInterval: 1_800, repeats: true) { [weak self] _ in
            DispatchQueue.main.async { self?.synchronize() }
        }

        let monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { [weak self] path in
            guard path.status == .satisfied else { return }
            DispatchQueue.main.async { self?.synchronize() }
        }
        monitor.start(queue: DispatchQueue(label: "WorldClock.NetworkPath"))
        pathMonitor = monitor
        synchronize()
    }

    public func currentDate() -> Date {
        anchorDate.addingTimeInterval(ProcessInfo.processInfo.systemUptime - anchorUptime)
    }

    public func synchronize() {
        guard !isSyncing else { return }
        isSyncing = true
        samples = []
        snapshot.status = .syncing
        querySample(index: 0)
    }

    private func querySample(index: Int) {
        NTPClient.query(host: host) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                if case let .success(sample) = result { self.samples.append(sample) }
                if index < 2 {
                    self.querySample(index: index + 1)
                } else {
                    self.finishSync()
                }
            }
        }
    }

    private func finishSync() {
        isSyncing = false
        guard let best = samples.min(by: { $0.roundTrip < $1.roundTrip }) else {
            snapshot.status = snapshot.lastSync == nil ? .offline : .stale
            return
        }

        anchorDate = best.measuredAt.addingTimeInterval(best.offset)
        anchorUptime = ProcessInfo.processInfo.systemUptime
        snapshot.status = .synced
        snapshot.host = host
        snapshot.lastSync = best.measuredAt
        snapshot.offset = best.offset
        snapshot.roundTrip = best.roundTrip
    }
}
