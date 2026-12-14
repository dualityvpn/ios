import NetworkLayer

struct SelectedServer {
    let selectedServer: RemoteVPNServer
    let pinger: HostPinger?
}


extension RemoteVPNServer {
    var selectedServer: SelectedServer {
        return .init(selectedServer: self, pinger: nil)
    }
}
