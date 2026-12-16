import SwiftUI

let type = DashboardStatusType.allCases.randomElement()!

@MainActor
struct DashboardStatusView: View {
    @State var currentTimerText = "00:00:00"
    @Binding var connectionStatus: ConnectionStatus
    @Binding var limits: NetworkLimits?
    @Binding var shouldTrafficBeVisible: Bool?
    @Binding var premiumPresented: Bool
    @Binding var referralPresented: Bool
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Spacer.fixedHeight(24)
            Spacer.fixedHeight(29)
                .frame(maxWidth: .infinity)
                .overlay {
                    if let limits, shouldTrafficBeVisible ?? true {
                        LimitsView(viewModel: LimitsViewModel(limits: limits))
                            .frame(height: 29)
                    }
                }
            Spacer.fixedHeight(24)
            HStack {
                OneText(text: currentTimerText, style: .openSansSemiBold65)
                    .onReceive(timer) { _ in
                        receiveUpdate()
                    }
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                Spacer()
                ConnectedInformationView()
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            }
            .padding(.horizontal)
            Spacer.fixedHeight(21)
            logo
            .overlay(alignment: .top) {
                if let isSuspended = limits?.isSuspended, isSuspended {
                    limitExhausted
                }         
            }
            Spacer()
        }
        .onChange(of: connectionStatus) { _ in
            receiveUpdate()
        }
    }
    
    var logo: some View {
        type
            .image(using: connectionStatus)
            .swiftUIImage
            .resizable()
            .scaledToFit()
            .frame(minHeight: 300, idealHeight: 349, maxHeight: 349)
    }
    
    private func receiveUpdate() {
        switch connectionStatus {
        case .disconnected, .connecting:
            currentTimerText = "00:00:00"
        case .connected(let info):
            let currentDate = Date()
            let timeInterval = currentDate.timeIntervalSince(info.connectedDate)
            currentTimerText = timeInterval.asString(style: .positional)
        }
    }
    
    private var limitExhausted: some View {
        VStack(alignment: .leading, spacing: 4) {
            OneText(text: Loc.Dashboard.LimitExhausted.title, style: .openSansSemiBold)
            OneText(text: Loc.Dashboard.LimitExhausted.description, style: .captureRegular)
            VStack(alignment: .leading, spacing: 2) {
                OneText(text: Loc.Dashboard.LimitExhausted.Invite.title, style: .openSansSemiBold14)
                OneText(text: Loc.Dashboard.LimitExhausted.Invite.description, style: .captureRegular)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background {
                Asset.BackgroundColor.gray1.swiftUIColor
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.top, 12)
            HStack(spacing: 8) {
                Spacer()
                OneButton(text: Loc.Dashboard.LimitExhausted.Invite.button, style: .smallBlue) {
                    referralPresented.toggle()
                }
                .fixedSize()
                OneButton(text: Loc.Dashboard.LimitExhausted.Button.title, style: .smallBlack) {
                    premiumPresented.toggle()
                }
                .fixedSize()
            }
            .padding(.top)
        }
        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
        .padding()
        .background {
            Asset.BackgroundColor.whitePrimary.swiftUIColor
                .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .padding(.horizontal)
    }
}

@available(iOS 17, macOS 14, *)
#Preview("Connected", traits: .sizeThatFitsLayout) {
    DashboardStatusView(
        connectionStatus: .constant(.connected(.init(connectedDate: Date()))),
        limits: .constant(.networkMock), shouldTrafficBeVisible: .constant(false), premiumPresented: .constant(false), referralPresented: .constant(false)
    )
}

@available(iOS 17, macOS 14, *)
#Preview("Disconnected", traits: .sizeThatFitsLayout) {
    DashboardStatusView(connectionStatus: .constant(.disconnected), limits: .constant(.networkMock), shouldTrafficBeVisible: .constant(false), premiumPresented: .constant(false), referralPresented: .constant(false))
}
