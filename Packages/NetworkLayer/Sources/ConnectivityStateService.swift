import Foundation
import Network

public enum TCPConnectionError: LocalizedError {
    case invalidPort
    case connectionFailed(Error)
    case timeout
    case inactiveApp
    
    public var errorDescription: String? {
        switch self {
        case .invalidPort:
            "Invalid port"
        case .connectionFailed(let error):
            "Connection failed due to checking connectivity: \(error.localizedDescription)"
        case .timeout:
            "Connection timeout"
        case .inactiveApp:
            "We closed the connection because we couldn’t verify it."
        }
    }
}

public final class ConnectivityStateService {
    let connectivityStatusQueue = DispatchQueue(label: "com.dualityvpn.connectivityState")
    
    public init() {
        
    }
    
    @discardableResult
    public func testTCPConnection(host: String, port: UInt16, timeout: Int = 5) async throws -> Bool {
        return try await withCheckedThrowingContinuation { continuation in
            let nwHost = NWEndpoint.Host(host)
            
            let tcpOptions = NWProtocolTCP.Options()
            tcpOptions.connectionTimeout = timeout
            
            guard let nwPort = NWEndpoint.Port(rawValue: port) else {
                continuation.resume(throwing: TCPConnectionError.invalidPort)
                return
            }
            
            let parameters = NWParameters(tls: nil, tcp: tcpOptions)
            
            if let isOption = parameters.defaultProtocolStack.internetProtocol as? NWProtocolIP.Options {
                isOption.version = .v4
                parameters.defaultProtocolStack.internetProtocol = isOption
            }
            let connection = NWConnection(host: nwHost, port: nwPort, using: parameters)
            connection.stateUpdateHandler = { state in
                print(state)
                switch state {
                case .ready:
                    continuation.resume(returning: true)
                    connection.cancel()
                case .failed(let error):
                    continuation.resume(throwing: error)
                    connection.cancel()
                default:
                    break
                }
            }
            
            let timeoutTask = DispatchWorkItem {
                if connection.state != .cancelled {
                    continuation.resume(throwing: TCPConnectionError.timeout)
                    connection.cancel()
                }
            }
            
            connection.start(queue: connectivityStatusQueue)
            connectivityStatusQueue.asyncAfter(deadline: .now() + Double(timeout), execute: timeoutTask)
        }
    }
}

