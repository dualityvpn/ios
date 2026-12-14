import SwiftUI

struct RoutingRuleSettingsView: View {
    @ObservedObject var viewModel: RoutingRuleSettingsViewModel
    @Environment(\.dismiss) private var dismiss
    @State var isServerSelectionPresented = false
    @State var isBypassSelectionPresented = false
    @State var isCoverageCountrySelectionPresented = false
    @State var isActorCountrySelectionPresented = false
    var body: some View {
        VStack(spacing: 8) {
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        section(name: Loc.CustomRouting.Name.title) {
                            OneField(viewModel: viewModel.titleFieldViewModel, style: .dark)
                        }
                        section(
                            name: Loc.CustomRouting.MainServer.title,
                            description: Loc.CustomRouting.MainServer.description,
                            ViewBuilder: mainServerSelection,
                            information: Toast(
                                message: Loc.CustomRouting.MainServer.Toast.description
                            )
                        )
                        if viewModel.routing.bypassStrategy != .allCountries {
                            section(
                                name: Loc.CustomRouting.Bypass.title,
                                description: Loc.CustomRouting.Bypass.description,
                                ViewBuilder: { bypass(scrollProxy: scrollProxy) },
                                information: Toast(
                                    message: Loc.CustomRouting.Exclusion.Toast.description
                                )
                            )
                        }
                        section(
                            name: Loc.CustomRouting.Direction.title,
                            description: Loc.CustomRouting.Direction.description,
                            ViewBuilder: { direction(scrollProxy: scrollProxy) },
                            information: Toast(
                                message: Loc.CustomRouting.Direction.Toast.description
                            )
                        )
                    }
                    Spacer.fixedHeight(30)
                        .padding(.top, 16)
                        .scrollIndicators(.hidden)
                }
                .scrollIndicators(.hidden)
            }
        }
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
        .sheet(isPresented: $isServerSelectionPresented) {
            PresentationDI.shared.routingSelection(items: [.excludeAll(isSelected: viewModel.routing.bypassStrategy == .allCountries)] + viewModel.getServers().map { LocationItem.server($0, isPremium: $0.isPremium, isSelected: viewModel.getServerSelectedStatus(serverID: $0.id)) }, selectedItem: nil) { item in
                switch item {
                case .excludeAll:
                    viewModel.didSelectExcludeAllServer()
                case .country:
                    break
                case let .server(server, _, _):
                    viewModel.didSelectRemoteServer(server)
                }
            }
        }
        .sheet(isPresented: $isBypassSelectionPresented) {
            PresentationDI.shared.routingSelection(items: viewModel.availableExclusionCountries().map { LocationItem.country($0, isSelected: viewModel.getBypassSelectedStatus(countryID: $0.id)) }, selectedItem: nil) { item in
                if case let .country(country, _) = item {
                    viewModel.changeBypass(country: country)
                  }
            }
        }
        .sheet(isPresented: $isCoverageCountrySelectionPresented) {
            PresentationDI.shared.routingSelection(items: viewModel.availableCoverageCountries().map { LocationItem.country($0, isSelected: $0.id == viewModel.getDirection().coverageCountry?.id) }, selectedItem: nil) { item in
                if case let .country(country, _) = item {
                    viewModel.updateCoverageDirection(country: country)
                  }
            }
        }
        .sheet(isPresented: $isActorCountrySelectionPresented) {
            PresentationDI.shared.routingSelection(items: viewModel.availableDestinationCountries().map { LocationItem.country($0, isSelected: $0.id == viewModel.getDirection().actorCountry?.id) }, selectedItem: nil) { item in
                if case let .country(country, _) = item {
                    viewModel.updateActorDirection(country: country)
                  }
            }
        }
    }
}

extension RoutingRuleSettingsView {
    @ViewBuilder
    private func mainServerSelection() -> some View {
        CountryDropdownButton(placeholder: RemoteVPNServer.serverPlaceholder(), selectedItem: viewModel.routing.selectedServer) {
            isServerSelectionPresented.toggle()
        }
    }
    
    @ViewBuilder
    private func section<Content: View>(
        name: String,
        description: String? = nil,
        ViewBuilder content: () -> Content,
        information: Toast? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    OneText(text: name  , style: .openSansSemiBold)
                    if let description {
                        OneText(text: description, style: .captureRegular)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                        
                    }
                }
                if let toast = information {
                    Spacer()
                    Button {
                        PresentationDI.shared.toastHandler.showToast(toast)
                    } label: {
                        Image(asset: Asset.Images.about)
                    }
                    .macOSButtonModifier()
                }
            }
            
            Spacer.fixedHeight(8)
            content()
        }
    }
    
    private func titleRow(
        type: RoutingType,
        index: Int, deleteAction: @escaping () -> Void
    ) -> some View {
        HStack {
            Button(action: deleteAction) {
                Image(asset: Asset.Images.deleteRow)
                    .renderingMode(.template)
                    .foregroundStyle(Asset.TextColor.red.swiftUIColor)
            }
        }
    }
    
    private func bypass(scrollProxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading) {
            ForEach(Array(viewModel.bypass.enumerated()), id: \.offset) { index, bypass in
                VStack(alignment: .leading) {
                    titleRow(type: .exclusion, index: index) {
                        withAnimation {
                            viewModel.onDeleteExclusion(index: index)
                        }
                    }
                    CountryDropdownButton(placeholder: Country.countryPlaceholder(), selectedItem: bypass) {
                        viewModel.selectedBypass(index: index)
                        isBypassSelectionPresented.toggle()
                    }
                }
            }
            Button {
                viewModel.addBypass()
                withAnimation {
                    scrollProxy.scrollTo("exclusion", anchor: .bottom)
                }
            } label: {
                HStack {
                    OneText(text: Loc.CustomRouting.AddAnotherButton.title, style: .openSansBold14)
                        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                    Image(asset: Asset.Images.plusIcon)
                }
                .padding(.vertical, 8)
            }
            .id("exclusion")
            .macOSButtonModifier()
            .disabled(viewModel.checkAvailableExclusionAddedButton())
            .opacity(viewModel.checkAvailableExclusionAddedButton() ? 0.5 : 1)
        }
    }
    
    private func direction(scrollProxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading) {
            ForEach(Array(viewModel.directions.enumerated()), id: \.offset) { index, value in
                VStack(alignment: .leading) {
                    titleRow(type: .direction, index: index) {
                        withAnimation {
                            viewModel.onDeleteDirection(index: index)
                        }
                    }
                    CountryDropdownButton(placeholder:
                        Country.countryPlaceholder(image: Asset.Images.location.swiftUIImage), selectedItem: viewModel.directions[index].coverageCountry) {
                        viewModel.selectedDirection(index: index)
                        isCoverageCountrySelectionPresented.toggle()
                    }
                    
                    CountryDropdownButton(placeholder:
                        Country.countryPlaceholder(image: Asset.Images.server.swiftUIImage), selectedItem: viewModel.directions[index].actorCountry) {
                        viewModel.selectedDirection(index: index)
                        isActorCountrySelectionPresented.toggle()
                    }
                }
            }
            Button {
                withAnimation {
                    viewModel.addDirection()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        scrollProxy.scrollTo("direction", anchor: .bottom)
                    }
                }
            } label: {
                HStack {
                    OneText(text: Loc.CustomRouting.AddAnotherButton.title, style: .openSansBold14)
                        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                    Image(asset: Asset.Images.plusIcon)
                }
                .padding(.vertical, 12)
            }
            .id("direction")
            .macOSButtonModifier()
            .disabled(viewModel.checkAvailableDirectionAddedButton())
            .opacity(viewModel.checkAvailableDirectionAddedButton() ? 0.5 : 1)
        }
    }
}

#Preview {
    RoutingRuleSettingsView(
        viewModel: .init(
            userRoutingModel: nil,
            routingRepository: ServicesDI.shared.routingRepository,
            serverRepository: ServicesDI.shared.serverRepository,
            countryService: ServicesDI.shared.countryService
        )
    )
}
