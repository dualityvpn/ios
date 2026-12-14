import SwiftUI

enum Connection: Codable {
    case rule(UserRoutingModel, index: Int)
    case remoteServer(RemoteVPNServer)
}

@MainActor
struct RuleNameView: View {
    let rule: UserRoutingModel
    let ip: String
    var body: some View {
        HStack {
            switch rule.bypassStrategy {
            case .allCountries:
                Asset.Images.excludeAll.swiftUIImage
            case .countriesList:
                rule.mainServer?
                    .flag?
                    .makeSmallImageFlag
            }
            Spacer.fixedWidth(8)
            OneText(text: rule.ruleName ?? rule.id, style: .bodyRegular)
            OneText(text: ip, style: .captureRegular)
        }
    }
}

@MainActor
struct LocationSelectionView: View {
    @ObservedObject var viewModel: LocationSelectionViewModel
    @Environment(\.dismiss) var dismiss
    
    let onSelect: (Connection) -> Void
    
    @State private var expandedRuleIDs: Set<String> = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: viewModel.rules.isEmpty ? 0 : 28) {
                section(
                    name: nil,
                    accessability: nil,
                    content: rules
                )
                section(
                    name: nil,
                    content: servers
                )
            }
        }
        .overlay(alignment: .bottom, content: {
            OneButton(text: viewModel.getButtonTitle(), image: viewModel.getButtonImage(), style: .black) {
                if let selectedConnection = viewModel.selectedConnection {
                    if viewModel.isLockedByPremium {
                        viewModel.showPlansView()
                    } else {
                        onSelect(selectedConnection)
                        dismiss.callAsFunction()
                    }
                }
            }
            #if os(macOS)
            .padding(.bottom)
            #endif
        })
        .padding(.horizontal)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
        .navigationDestination(isPresented: $viewModel.showingPlansView) {
            PresentationDI.shared.subscriptionsView()
        }
        .navigationTitle(Loc.Settings.selectServer)
        
    }
    
    @ViewBuilder
    private func rules() -> some View {
        ForEach(viewModel.rules.indices, id: \.self) { index in
            let rule = viewModel.rules[index]
            Button {
                viewModel.selectedConnection(connection: .rule(rule, index: index))
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    RoutingDetailView(rule: rule, index: index, buttonTitle: Loc.CustomRouting.Settings.button, style: .serverList(isSelected: viewModel.selectedConnection?.rule == rule))
                }
            }
            .macOSButtonModifier()
            .padding(.vertical, 12)
            .divided()
        }
    }
    
    @ViewBuilder
    private func servers() -> some View {
        ForEach(viewModel.locationInformationServers) { server in
            Button(action: {
                viewModel.selectedConnection(connection: server.connection, isLockedByPremium: server.isLockedByPremium)
            }, label: {
                LocationRowView(
                    content: LocationInformationView(viewModel: server),
                    isLockedByPremium: server.isLockedByPremium,
                    isSelected: server.isSelected
                )
            })
            .macOSButtonModifier()
            .divided(condition: server != viewModel.locationInformationServers.last)
        }
    }
    
    @ViewBuilder
    private func section<Content: View>(
        name: String?,
        description: String? = nil,
        accessability: (() -> AnyView)? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                HStack {
                    if let name {
                        OneText(text: name, style: .openSansSemiBold)
                    }
                    Spacer()
                    if let accessability {
                        accessability()
                    }
                }
            }
            if let description {
                OneText(text: description, style: .bodyRegular)
                    .multilineTextAlignment(.leading)
            }
            content()
        }
    }
}
