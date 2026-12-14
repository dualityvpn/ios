import SwiftUI

@MainActor
struct ConnectionButtonView: View {
    @Binding var connectionStatus: ConnectionStatus
    @Binding var isLoading: Bool
    @Binding var isRequestingAvailableServers: Bool
    
    @State private var dotCount: Int = 1
    private let maxDots = 3
    private let timer = Timer.publish(every: 0.3, on: .main, in: .common).autoconnect()
    
    var onConnect: () -> Void
    
    var body: some View {
        OneButton(text: textLabel, disabled: isRequestingAvailableServers &&
                  !connectionStatus.isConnected &&
                  isLoading, style: .white, onTap: {
            onConnect()
        })
        .onReceive(timer) { _ in
            if isLoading || connectionStatus == .connecting {
                dotCount = (dotCount + 1) % (maxDots + 1)
            } else {
                dotCount = 1
            }
        }
    }
    
    private var textLabel: String {
        switch (connectionStatus, isLoading) {
        case (_, true):
            return "\(Loc.Dashboard.ButtonTitle.connecting)\(dotsText)"
        case (.disconnected, _):
            return Loc.Dashboard.ButtonTitle.connect
        case (.connecting, _):
            return "\(Loc.Dashboard.ButtonTitle.connecting)\(dotsText)"
        case (.connected, _):
            return Loc.Dashboard.ButtonTitle.disconnect
        }
    }
    
    private var dotsText: String {
        return String(repeating: ".", count: dotCount)
    }
}
