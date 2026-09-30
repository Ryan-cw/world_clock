import Foundation

public struct NTPSample: Equatable, Sendable {
    public let offset: TimeInterval
    public let roundTrip: TimeInterval
    public let measuredAt: Date

    public init(offset: TimeInterval, roundTrip: TimeInterval, measuredAt: Date) {
        self.offset = offset
        self.roundTrip = roundTrip
        self.measuredAt = measuredAt
    }
}

public enum NTPPacket {
    public static let unixEpochOffset: UInt64 = 2_208_988_800

    public static func makeRequest(at date: Date) -> (data: Data, transmitTimestamp: UInt64) {
        var data = Data(repeating: 0, count: 48)
        data[0] = 0x23
        data[1] = 0
        let timestamp = timestamp(for: date)
        write(timestamp, to: &data, at: 40)
        return (data, timestamp)
    }

    public static func parseResponse(_ data: Data, sentTimestamp: UInt64, receivedAt: Date) throws -> NTPSample {
        guard data.count >= 48 else { throw NTPError.invalidPacket }
        let header = data[0]
        let version = (header >> 3) & 0x07
        let mode = header & 0x07
        guard (version == 3 || version == 4), mode == 4 else { throw NTPError.invalidPacket }
        guard (header >> 6) != 3 else { throw NTPError.unsynchronized }
        let stratum = data[1]
        guard (1...15).contains(stratum) else { throw NTPError.unsynchronized }

        let origin = read(from: data, at: 24)
        let receive = read(from: data, at: 32)
        let transmit = read(from: data, at: 40)
        guard origin == sentTimestamp, receive != 0, transmit != 0 else { throw NTPError.invalidPacket }

        let t1 = seconds(for: sentTimestamp)
        let t2 = seconds(for: receive)
        let t3 = seconds(for: transmit)
        let t4 = receivedAt.timeIntervalSince1970
        let offset = ((t2 - t1) + (t3 - t4)) / 2
        let delay = max(0, (t4 - t1) - (t3 - t2))
        return NTPSample(offset: offset, roundTrip: delay, measuredAt: receivedAt)
    }

    public static func timestamp(for date: Date) -> UInt64 {
        let seconds = max(0, date.timeIntervalSince1970)
        let whole = UInt64(seconds) + unixEpochOffset
        let fraction = UInt64((seconds - floor(seconds)) * 4_294_967_296.0)
        return (whole << 32) | min(fraction, UInt64.max & 0xFFFF_FFFF)
    }

    private static func seconds(for timestamp: UInt64) -> TimeInterval {
        let whole = timestamp >> 32
        let fraction = timestamp & 0xFFFF_FFFF
        return TimeInterval(whole - unixEpochOffset) + TimeInterval(fraction) / 4_294_967_296.0
    }

    private static func read(from data: Data, at offset: Int) -> UInt64 {
        data[offset..<(offset + 8)].reduce(UInt64(0)) { ($0 << 8) | UInt64($1) }
    }

    private static func write(_ value: UInt64, to data: inout Data, at offset: Int) {
        for index in 0..<8 {
            data[offset + index] = UInt8((value >> UInt64(56 - index * 8)) & 0xFF)
        }
    }
}

public enum NTPError: Error, Equatable {
    case invalidPacket
    case unsynchronized
    case timeout
    case connectionFailed
}
