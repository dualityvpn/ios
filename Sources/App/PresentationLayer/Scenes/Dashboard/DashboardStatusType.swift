enum DashboardStatusType: CaseIterable {
    case figure
    
    fileprivate enum Status {
        case connected
        case disconnected
    }
    
    func image(using connectionStatus: ConnectionStatus) -> ImageAsset {
        switch (self, connectionStatus.dashboardStatus) {
        case (.figure, .disconnected):
            return Asset.Images.Dashboard.figureDisconnected
        case (.figure, .connected):
            return Asset.Images.Dashboard.figureConnected
        }
    }
}

private extension ConnectionStatus {
    var dashboardStatus: DashboardStatusType.Status {
        switch self {
        case .disconnected, .connecting:
            return .disconnected
        case .connected:
            return .connected
        }
    }
}
