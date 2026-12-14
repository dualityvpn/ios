import SwiftUI
import CoreLayer

struct RoutingDetailsView: View {
    let rule: UserRoutingModel
    let style: RoutingDetailsStyle
    
    var body: some View {
        switch style {
        case .`default`, .dark:
            routingDetail()
        case .serverList(let isSelected):
            routingServerDetails(isSelected: isSelected)
        }
        
    }
}

extension RoutingDetailsView {
    
    @ViewBuilder
    private func routingDetail() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            switch rule.bypassStrategy {
            case .allCountries:
                verticalSection(name: Loc.Routing.CustomRouting.YourRules.mainServer) {
                    tinyExcludeAllView()
                }
            case .countriesList(let array):
                if let mainServer = rule.mainServer {
                    verticalSection(name: Loc.Routing.CustomRouting.YourRules.mainServer) {
                        tinyCountryView(country: mainServer.country)
                    }
                }
                if let exlusionCountry = array.first {
                    verticalSection(name: Loc.Routing.CustomRouting.YourRules.bypass) {
                        tinyCountryView(country: exlusionCountry)
                    }
                }
            }
            if let direction = rule.directions.first {
                verticalSection(name: Loc.Routing.CustomRouting.YourRules.direction) {
                    directionView(direction: direction)
                }
            }
        }
    }
    
    @ViewBuilder
    private func routingServerDetails(isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                switch rule.bypassStrategy {
                case .allCountries:
                    horizontalSection(name: Loc.Routing.CustomRouting.YourRules.mainServer) {
                        tinyExcludeAllView(showingFlag: false)
                    }
                case .countriesList(let array):
                    if let mainServer = rule.mainServer {
                        horizontalSection(name: Loc.Routing.CustomRouting.YourRules.mainServer) {
                            OneText(text: mainServer.country.country, style: .captureRegular)
                                .foregroundStyle(style.textColor)
                        }
                    }
                    if let bypassCountry = array.first {
                        horizontalSection(name: Loc.Routing.CustomRouting.YourRules.bypass) {
                            OneText(text: bypassCountry.country, style: .captureRegular)
                                .foregroundStyle(style.textColor)
                        }
                    }
                }
                Spacer()
                CheckView(isSelected: isSelected)
            }
            if let direction = rule.directions.first {
                horizontalSection(name: Loc.Routing.CustomRouting.YourRules.direction) {
                    OneText(text: "\(direction.coverageCountry.country), \(direction.actorCountry.country)", style: .captureRegular)
                        .foregroundStyle( Asset.TextColor.grayNew.swiftUIColor)
                }
            }
          
        }
    }
    
    @ViewBuilder
    private func verticalSection<Content: View>(name: String, ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            OneText(text: name, style: .openSansSemiBold)
                .foregroundColor(style.textColor)
            content()
        }
    }
    
    @ViewBuilder
    private func horizontalSection<Content: View>(name: String, ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 4) {
            OneText(text: name, style: .openSansSemiBold12)
                .foregroundColor(style.textColor)
            content()
        }
    }
    
    @ViewBuilder
    private func directionView(direction: Direction) -> some View {
        HStack(spacing: 8) {
            tinyCountryView(country: direction.coverageCountry)
            Asset.Images.routingDirection.swiftUIImage
            tinyCountryView(country: direction.actorCountry)
        }
    }
    
    @ViewBuilder
    private func tinyExcludeAllView(showingFlag: Bool = true) -> some View {
        HStack(alignment: .top, spacing: 4) {
            if showingFlag {
                Asset.Images.excludeAll.swiftUIImage
                    .resizable()
                    .frame(width: 22, height: 16)
            }
            OneText(text: Loc.CustomRouting.MainServer.ExcludeAll.title, style: .openSansRegular14)
                .foregroundColor(style.textColor)
        }
    }
    
    @ViewBuilder
    private func tinyCountryView(country: Country) -> some View {
        HStack(spacing: 4) {
            country.flag?
                .makeRectangularSmallImageFlag
            OneText(text: country.country, style: .openSansRegular14)
                .foregroundStyle(style.textColor)
        }
    }
}

extension RoutingDetailsView {
    enum Style {
        case `default`, minimalism
    }
}
