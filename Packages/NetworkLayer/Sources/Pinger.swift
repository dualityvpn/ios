import SwiftyPing
import Foundation

public final class HostPinger: ObservableObject {
    @Published public var latency: TimeInterval = 0
    
    private let host: String
    private var pinger: SwiftyPing?

    public init(host: String) {
        self.host = host
        self.pinger = try? SwiftyPing(host: host, configuration: .init(interval: 7), queue: DispatchQueue.global())
        
        pinger?.observer = { [weak self] response in
            guard response.error == nil else {
                return
            }
            
            self?.latency = response.duration
        }
    }
    
    public func startMonitoring() {
        try? pinger?.startPinging()
    }
    
    public func stopMonitoring() {
        try? pinger?.stopPinging()
    }
}

public final class PingerStorage {
    public init() {}
    
    private var pings = [String: HostPinger]()
    
    public func hostPinger(for host: String) -> HostPinger {
        if let pinger = pings[host] {
            pinger.startMonitoring()
            return pinger
        }
        
        let pinger = HostPinger(host: host)
        pinger.startMonitoring()
        pings[host] = pinger
        
        return pinger
    }
  
}
