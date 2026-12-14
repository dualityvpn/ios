import SwiftUI

struct RoutingOnboardView: View {
    
    @State private var showRoutingCreation = false
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            information
                .padding(.bottom, 32)
            OneButton(text: Loc.RoutingOnboarding.Button.title, style: .white) {
                showRoutingCreation.toggle()
            }
#if os(macOS)
            .padding()
#endif
        }
        .padding(.horizontal)
        .background(alignment: .top, content: {
            Image(asset: Asset.Images.routingOnboardBackground)
                .resizable()
                .scaledToFit()
                .frame(idealWidth: .infinity)
#if os(iOS)
                .offset(y: -30)
#endif
        })
        .gradientBackground()
#if os(iOS)
        .whiteBackButton()
#else
        .navigationTitle(Loc.Routing.Routing.title)
#endif
        
        .navigationDestination(isPresented: $showRoutingCreation) {
            PresentationDI.shared.routingRuleView(type: .create, isFirstLaunch: true)
        }
        .onDisappear {
            GlobalUserDefaults.isFirstLaunchRoutingUserDefaults.wrappedValue = false
        }
    }
    
    var information: some View {
        VStack(alignment: .leading, spacing: 0) {
            OneText(text: Loc.Network.CustomRouting.description, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            Spacer.fixedHeight(24)
            VStack(alignment: .leading, spacing: 40) {
                ForEach(RoutingInformationRow.allCases, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        item
                            .image
                            .renderingMode(.template)
                            .foregroundStyle(Asset.BackgroundColor.whitePrimary.swiftUIColor)
                        VStack(alignment: .leading, spacing: 4) {
                            OneText(text: item.title, style: .openSansSemiBold)
                                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                            OneText(text: item.description, style: .openSansRegular14)
                                .foregroundStyle(Asset.TextColor.grayDescription.swiftUIColor)
                        }
                    }
                }
            }
        }
        .padding(EdgeInsets(top: 26, leading: 16, bottom: 26, trailing: 16))
        .background {
            Asset.BackgroundColor.darkBlue.swiftUIColor
                .opacity(0.4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

extension RoutingOnboardView {
    enum RoutingInformationRow: CaseIterable {
        case excludeCountries, direct, excludeEverything
        
        var title: String {
            switch self {
            case .excludeCountries:
                return Loc.Routing.EmptyState.Feature1.title
            case .direct:
                return Loc.Routing.EmptyState.Feature2.title
            case .excludeEverything:
                return Loc.RoutingOnboarding.ExcludeEverything.title
            }
        }
        
        var description: String {
            switch self {
            case .excludeCountries:
                return Loc.RoutingOnboarding.ExcludeCountries.description
            case .direct:
                return Loc.RoutingOnboarding.DirectTraffic.description
            case .excludeEverything:
                return Loc.RoutingOnboarding.ExcludeEverything.description
            }
        }
        
        var image: Image {
            switch self {
            case .excludeCountries:
                return Asset.Images.planetIcon.swiftUIImage
            case .direct:
                return Asset.Images.routing.swiftUIImage
            case .excludeEverything:
                return Asset.Images.settings.swiftUIImage
            }
        }
    }
}

#Preview {
    RoutingOnboardView()
}
