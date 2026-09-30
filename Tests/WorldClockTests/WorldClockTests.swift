import Foundation
import XCTest
@testable import WorldClockKit

final class WorldClockTests: XCTestCase {
    func testCatalogIsLargeAndHasUniqueIDs() {
        let ids = CityCatalog.all.map(\.id)
        XCTAssertGreaterThanOrEqual(ids.count, 90)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testNTPPacketCalculatesOffsetAndRoundTrip() throws {
        let requestDate = Date(timeIntervalSince1970: 100)
        let request = NTPPacket.makeRequest(at: requestDate)
        var response = Data(repeating: 0, count: 48)
        response[0] = 0x24
        response[1] = 1
        write(request.transmitTimestamp, to: &response, at: 24)
        write(NTPPacket.timestamp(for: Date(timeIntervalSince1970: 100.15)), to: &response, at: 32)
        write(NTPPacket.timestamp(for: Date(timeIntervalSince1970: 100.151)), to: &response, at: 40)

        let sample = try NTPPacket.parseResponse(
            response,
            sentTimestamp: request.transmitTimestamp,
            receivedAt: Date(timeIntervalSince1970: 100.061)
        )

        XCTAssertEqual(sample.offset, 0.12, accuracy: 0.001)
        XCTAssertEqual(sample.roundTrip, 0.06, accuracy: 0.001)
    }

    @MainActor
    func testCityStorePreventsDuplicatesAndPersistsOrder() {
        let suiteName = "WorldClockTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CityStore(defaults: defaults)
        let london = CityCatalog.all.first { $0.id == "london" }!
        store.add(london)
        store.add(london)
        XCTAssertEqual(store.cities.filter { $0.id == "london" }.count, 1)

        store.move(fromOffsets: IndexSet(integer: 2), toOffset: 0)
        let reloaded = CityStore(defaults: defaults)
        XCTAssertEqual(reloaded.cities.first?.id, "london")

        store.move(cityID: "london", before: "beijing")
        XCTAssertEqual(Array(store.cities.map(\.id).prefix(3)), ["local", "london", "beijing"])
    }

    func testTimeFormattingRecognizesDayRelationAndOffset() {
        let date = Date(timeIntervalSince1970: 1_725_000_000)
        let tokyo = TimeZone(identifier: "Asia/Tokyo")!
        XCTAssertFalse(TimeFormatter.clockString(for: date, in: tokyo, precision: .millisecond).isEmpty)
        XCTAssertFalse(TimeFormatter.dateString(for: date, in: tokyo).isEmpty)
        XCTAssertFalse(TimeFormatter.dayRelation(for: date, in: tokyo).isEmpty)
        XCTAssertFalse(TimeFormatter.offsetString(for: date, in: tokyo).isEmpty)
    }

    private func write(_ value: UInt64, to data: inout Data, at offset: Int) {
        for index in 0..<8 {
            data[offset + index] = UInt8((value >> UInt64(56 - index * 8)) & 0xFF)
        }
    }
}
