import SwiftUI
#if os(iOS)
import SwipeActions
#endif
struct RoutingListView: View {
    
    @ObservedObject var viewModel: RoutingListViewModel
    @State private var selectedRule: UserRoutingModel?
    
    @State private var showRuleCreationView = false
    @State private var showEditRuleView = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer.fixedHeight(16)
            List {
                if viewModel.rules.isEmpty {
                    section(name: Loc.Network.CustomRouting.title) {
                        VStack(alignment:.leading, spacing: 0) {
                            OneText(text: Loc.Network.CustomRouting.description, style: .openSansRegular14)
                                .foregroundStyle(Asset.TextColor.textGray.swiftUIColor)
                                .padding(.trailing, 66)
                            Spacer.fixedHeight(24)
                            vpnInformation()
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
                content
                Spacer()
                    .frame(height: 60)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            
            OneButton(text: Loc.Routing.CustomRouting.createNewRule, style: .black) {
                showRuleCreationView.toggle()
            }
            #if os(iOS)
            .padding(.horizontal, 16)
            #else
            .padding(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
            #endif
        }
        .navigationTitle(Loc.Routing.Routing.title)
        .navigationDestination(isPresented: $showRuleCreationView) {
            PresentationDI.shared.routingRuleView(type: .create)
        }
        .navigationDestination(isPresented: $showEditRuleView) {
            if let rule = selectedRule {
                PresentationDI.shared.routingRuleView(rule: rule, type: .edit)
            }
        }
    }
    
    private var content: some View {
        return  Section {
            ForEach(viewModel.rules, id: \.id) { rule in
                if let index = viewModel.getIndexRules(rule: rule) {
                    #if os(iOS)
                    SwipeView {
                        RoutingDetailView(rule: rule, index: index, buttonTitle: Loc.CustomRouting.Settings.button)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedRule = rule
                                showEditRuleView.toggle()
                            }
                    } trailingActions: { _ in
                        SwipeAction {
                            withAnimation {
                                viewModel.deleteRule(rule: rule)
                            }
                        } label: { _ in
                            Image(asset: Asset.Images.deleteRow)
                        } background: { _ in
                            Asset.BackgroundColor.blackPrimary.swiftUIColor
                        }
                        .allowSwipeToTrigger()
                    }
                    #else
                    RoutingDetailView(rule: rule, index: index, buttonTitle: Loc.CustomRouting.Settings.button)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedRule = rule
                            showEditRuleView.toggle()
                        }
                        .contextMenu {
                            Button {
                                withAnimation {
                                    viewModel.deleteRule(rule: rule)
                                }
                            } label: {
                                Text(Loc.Common.delete)
                            }
                        }
                    #endif
                }
            }
        }
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16))
        .listRowSeparator(.hidden)
    }
    
    @ViewBuilder
    func menuItems(rule: UserRoutingModel) -> some View {
        Group {
            Button("Delete", action: { viewModel.deleteRule(rule: rule) })
        }
    }
    
    @ViewBuilder
    private func section<Content: View>(name: String, ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            OneText(text: name, style: .openSansBold16)
            content()
        }
    }
    
    private func vpnInformation() -> some View {
        VStack(alignment: .leading, spacing: 0) {
            OneText(text: Loc.Network.CustomRouting.description, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                .fixedSize(horizontal: false, vertical: true)
            Spacer.fixedHeight(24)

            ForEach(RoutingFeature.allCases, id: \.title) { feature in
                HStack(alignment: .top, spacing: 10) {
                    feature.image
                        .foregroundStyle(Asset.TextColor.textGray.swiftUIColor)
                    VStack(alignment: .leading, spacing: 0) {
                        OneText(text: feature.title, style: .openSansSemiBold)
                            .foregroundStyle(Asset.TextColor.textGray.swiftUIColor)
                        OneText(text: feature.description, style: .openSansRegular14)
                            .foregroundStyle(Asset.BackgroundColor.gray4.swiftUIColor)
                    }
                }
                .padding(.bottom, feature.bottomPadding)
            }
        }
        .padding(EdgeInsets(top: 26, leading: 16, bottom: 0, trailing: 16))
        .background(Asset.BackgroundColor.gray.swiftUIColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))

    }
}

extension RoutingListView {
    enum RoutingFeature: CaseIterable {
        case excludeCountries, directTraffic, multipleRules, fullControl

        var title: String {
            switch self {
            case .excludeCountries:
                return Loc.Routing.EmptyState.Feature1.title
            case .directTraffic:
                return Loc.Routing.EmptyState.Feature2.title
            case .multipleRules:
                return Loc.Routing.EmptyState.Feature3.title
            case .fullControl:
                return Loc.Routing.EmptyState.Feature4.title
            }
        }

        var description: String {
            switch self {
            case .excludeCountries:
                return Loc.Routing.EmptyState.Feature1.description
            case .directTraffic:
                return Loc.Routing.EmptyState.Feature2.description
            case .multipleRules:
                return Loc.Routing.EmptyState.Feature3.description
            case .fullControl:
                return Loc.Routing.EmptyState.Feature4.description
            }
        }

        var image: Image {
            switch self {
            case .excludeCountries:
                return Asset.Images.planetIcon.swiftUIImage
                    .renderingMode(.template)
            case .directTraffic:
                return Asset.Images.routingIcon.swiftUIImage
                    .renderingMode(.template)
            case .multipleRules:
                return Asset.Images.linkIcon.swiftUIImage
                    .renderingMode(.template)
            case .fullControl:
                return Asset.Images.shieldIcon.swiftUIImage
                    .renderingMode(.template)
            }
        }

        var bottomPadding: CGFloat {
            switch self {
            case .excludeCountries, .directTraffic, .multipleRules:
                return 40
            case .fullControl:
                return 26
            }
        }
    }
}

