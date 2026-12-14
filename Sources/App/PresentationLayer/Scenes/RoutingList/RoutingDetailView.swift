import SwiftUI

enum RoutingDetailsStyle {
    case `default`, serverList(isSelected: Bool), dark
    
    var textColor: Color {
        switch self {
        case .default:
            return Asset.TextColor.textPrimary.swiftUIColor
        case .serverList:
            return Asset.TextColor.grayNew.swiftUIColor
        case .dark:
            return Asset.TextColor.white.swiftUIColor
        }
    }
    var backgroundColor: Color {
        switch self {
        case .default:
            return Asset.BackgroundColor.gray.swiftUIColor
        case .serverList, .dark:
            return .clear
        }
    }
    
    var buttonStyle: OneButton.Style {
        switch self {
        case .default, .serverList:
            return .minimizedWhite
        case .dark:
            return .minimizedDark
        }
    }
    
    var paddingValue: CGFloat {
        switch self {
        case .default, .serverList:
            16
        case .dark:
            0
        }
    }
    
    var indexTextColor: Color {
        switch self {
        case .dark:
            return Asset.TextColor.textPrimary.swiftUIColor
        case .default, .serverList:
            return Asset.TextColor.white.swiftUIColor
        }
    }
    
    var indexBackgroundColor: Color {
        switch self {
        case .dark:
            return Asset.BackgroundColor.grayLight.swiftUIColor
        case .default, .serverList:
            return Asset.TextColor.textGray.swiftUIColor
        }
    }
    
}

struct RoutingDetailView: View {
    let rule: UserRoutingModel
    let index: Int
    let buttonTitle: String
    var style: RoutingDetailsStyle = .`default`
    var action: (() -> Void)? = nil
    var body: some View {
        switch style {
        case .`default`:
            routingDetail()
        case .dark:
            routingDetail(cornerRadius: 0)
        case .serverList(let isSelected):
            routingServerDetails(isSelected: isSelected)
        }
    }
}

extension RoutingDetailView {
    
    @ViewBuilder
    private func routingDetail(cornerRadius: CGFloat = 20) -> some View {
        VStack(alignment: .leading) {
            HStack(spacing: 0) {
                OneText(text: String(index + 1), style: .bodyRegular)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(style.indexTextColor)
                    .background(style.indexBackgroundColor)
                    .clipShape(Circle())
                Spacer.fixedWidth(16)
                
                OneText(text: rule.ruleName ?? rule.id, style: .bodyRegular)
                    .foregroundColor(style.textColor)
                Spacer()
                OneButton(text: buttonTitle, style: style.buttonStyle) {
                    action?()
                }
            }
            Spacer.fixedHeight(20)
            RoutingDetailsView(rule: rule, style: style)
        }
        .padding(style.paddingValue)
        .background(style.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
    
    @ViewBuilder
    private func routingServerDetails(isSelected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                OneText(text: String(index + 1), style: .bodyRegular)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(style.indexTextColor)
                    .background(style.indexBackgroundColor)
                    .clipShape(Circle())
                Spacer.fixedWidth(12)
                
                OneText(text: rule.ruleName ?? rule.id, style: .bodyRegular)
                    .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
                Spacer()
            }
            RoutingDetailsView(rule: rule, style: style)
                .padding(.leading, 36)
        }
    }
    
}

#Preview {
    RoutingDetailView(rule: .init(index: 100, directions: [.init(coverageCountry: .init(isoCode: "RU"), actorCountry: .init(isoCode: "RU"))]), index: 0, buttonTitle: "Settings", action: {})
}
