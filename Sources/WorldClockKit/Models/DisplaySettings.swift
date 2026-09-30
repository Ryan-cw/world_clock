import Foundation

public enum DisplayPrecision: String, CaseIterable, Identifiable, Codable, Sendable {
    case minute
    case second
    case millisecond

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .minute: "分"
        case .second: "秒"
        case .millisecond: "毫秒"
        }
    }

    public var refreshInterval: TimeInterval {
        switch self {
        case .minute: 60
        case .second: 1
        case .millisecond: 1.0 / 30.0
        }
    }
}

public enum AppearanceMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .system: "跟随系统"
        case .light: "明亮"
        case .dark: "暗黑"
        }
    }
}

public enum SyncStatus: String, Sendable {
    case idle
    case syncing
    case synced
    case stale
    case offline

    public var label: String {
        switch self {
        case .idle: "等待校时"
        case .syncing: "同步中"
        case .synced: "已同步"
        case .stale: "校时已过期"
        case .offline: "离线"
        }
    }
}

public struct SyncSnapshot: Sendable {
    public var status: SyncStatus = .idle
    public var host = "time.google.com"
    public var lastSync: Date?
    public var offset: TimeInterval?
    public var roundTrip: TimeInterval?

    public init() {}
}
