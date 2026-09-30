import Foundation
@preconcurrency import Network

public enum NTPClient {
    public static func query(host: String, completion: @escaping @Sendable (Result<NTPSample, Error>) -> Void) {
        let connection = NWConnection(host: NWEndpoint.Host(host), port: NWEndpoint.Port(rawValue: 123)!, using: .udp)
        let queue = DispatchQueue(label: "WorldClock.NTP")
        let state = QueryState()
        let request = NTPPacket.makeRequest(at: Date())

        let finish: @Sendable (Result<NTPSample, Error>) -> Void = { result in
            state.finish(result, connection: connection, completion: completion)
        }

        connection.stateUpdateHandler = { newState in
            switch newState {
            case .ready:
                connection.send(content: request.data, completion: .contentProcessed { error in
                    if let error { finish(.failure(error)) }
                    else {
                        connection.receiveMessage { data, _, _, error in
                            if let error { finish(.failure(error)) }
                            else if let data {
                                let result = Result { try NTPPacket.parseResponse(data, sentTimestamp: request.transmitTimestamp, receivedAt: Date()) }
                                finish(result)
                            } else {
                                finish(.failure(NTPError.invalidPacket))
                            }
                        }
                    }
                })
            case .failed:
                finish(.failure(NTPError.connectionFailed))
            case .cancelled:
                finish(.failure(NTPError.connectionFailed))
            default:
                break
            }
        }
        connection.start(queue: queue)
        queue.asyncAfter(deadline: .now() + 2) {
            finish(.failure(NTPError.timeout))
        }
    }
}

private final class QueryState: @unchecked Sendable {
    private let lock = NSLock()
    private var completed = false

    func finish(_ result: Result<NTPSample, Error>, connection: NWConnection, completion: @escaping @Sendable (Result<NTPSample, Error>) -> Void) {
        lock.lock()
        guard !completed else {
            lock.unlock()
            return
        }
        completed = true
        lock.unlock()
        connection.cancel()
        completion(result)
    }

    func finish(error: NWError, connection: NWConnection, completion: @escaping @Sendable (Result<NTPSample, Error>) -> Void) {
        finish(.failure(error), connection: connection, completion: completion)
    }
}
