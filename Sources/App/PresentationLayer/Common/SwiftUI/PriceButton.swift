import SubscriptionService
import SwiftUI
#if os(iOS)
import UIKit
#endif

struct PriceButton: View {
    
    enum SubscriptionType {
        case basic(package: String), premium(package: String)
        
        var title: String {
            switch self {
            case .basic:
                return Loc.Account.Subscription.SubscriptionType.basic
            case .premium:
                return Loc.Common.premium
            }
        }
        
        var descriptionItems: [String] {
            switch self {
            case .basic(let package):
                return [
                    package,
                    Loc.Subscriptions.Basic.description,
                    Loc.Subscriptions.Basic.description2,
                    Loc.Subscriptions.Basic.description3,
                    Loc.Subscriptions.Feature.upTo(DualityConfig.Plans.Basic.maxDevices)
                ]
            case .premium(let package):
                return [
                    package,
                    Loc.Subscriptions.Premium.description,
                    Loc.Subscriptions.Premium.description3,
                    Loc.Subscriptions.Feature.upTo(DualityConfig.Plans.Premium.maxDevices)
                ]
            }
        }
        
        enum Duration {
            case monthly, yearly
        }
    }
    
    enum Size {
        case small, medium
        
        var frame: CGRect {
            switch self {
            case .small:
                return CGRect(x: 0, y: 0, width: 114, height: 114)
            case .medium:
                return CGRect(x: 0, y: 0, width: 176, height: 284)
            }
        }
        
        var pricePadding: CGFloat {
            switch self {
            case .small:
                return 8
            case .medium:
                return 24
            }
        }
    }
    
    let title: String?
    let subscriptionType: SubscriptionType?
    let description: String?
    let price: String
    let package: String?
    let size: Size
    let isLoading: Bool
    let isSelected: Bool
    let action: (() -> Void)?
    
#if os(iOS)
    private let generator = UIImpactFeedbackGenerator(style: .medium)
#endif
    
    
    init(title: String? = nil, description: String? = nil, price: String, package: String? = nil, type: SubscriptionType? = nil, size: Size = .small, isSelected: Bool, action: (() -> Void)? = nil) {
        self.title = title
        self.description = description
        self.price = price
        self.package = package
        self.subscriptionType = type
        self.size = size
        self.isLoading = false
        self.isSelected = isSelected
        self.action = action
    }
    
    init(isLoading: Bool = false, isSelected: Bool = false, type: SubscriptionType? = nil, package: String? = nil, size: Size = .small) {
        self.title = nil
        self.description = nil
        self.price = ""
        self.package = package
        self.subscriptionType = type
        self.size = size
        self.isLoading = isLoading
        self.action = nil
        self.isSelected = isSelected
    }
    
    var body: some View {
        Button {
#if os(iOS)
            generator.impactOccurred()
#endif
            action?()
        } label: {
            VStack(alignment: .leading, spacing: .zero) {
                if isLoading {
                    ProgressView()
                } else {
                    selectedIcon(isSelected: isSelected)
                    if let title {
                        HStack {
                            OneText(text: title, style: .openSansSemiBold)
                                .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                        }
                    }
                    HStack {
                        OneText(text: price, style: .openSansSemiBold24)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                        Spacer()
                    }
                    .padding(.top, size.pricePadding)
                    
                    if let package {
                        OneText(text: package, style: .bodyRegular)
                            .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                            .padding(.top, 8)
                    }
                    
                    if let description {
                        OneText(text: description, style: .openSansRegular14)
                            .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                            .padding(.bottom, 16)
                    }
                    if let descriptionItems = subscriptionType?.descriptionItems {
                        ForEach(descriptionItems, id: \.self) { text in
                            HStack(spacing: 0) {
                                Circle()
                                    .frame(width: 8, height: 8)
                                    .padding(.trailing, 8)
                                    .foregroundStyle(Asset.BackgroundColor.blackPrimary.swiftUIColor)
                                OneText(text: text, style: .captureRegular)
                                    .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(.bottom, 4)
                        }
                    }
                    Spacer()
                }
            }
            .padding(.horizontal)
            .frame(minWidth: size.frame.width, idealWidth: size.frame.width, minHeight: size.frame.height)
            .background(isSelected ? Asset.BackgroundColor.gray.swiftUIColor : Asset.BackgroundColor.whitePrimary.swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(content: {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Asset.TextColor.grayNew.swiftUIColor, lineWidth: 1)
                    .padding(1)
            })
        }
        .macOSButtonModifier()
    }
    
    private func selectedIcon(isSelected: Bool) -> some View {
        HStack {
            Spacer()
            Circle()
                .frame(width: 24, height: 24)
                .foregroundStyle(isSelected ? Asset.BackgroundColor.blackPrimary.swiftUIColor : Asset.BackgroundColor.gray.swiftUIColor)
                .overlay(alignment: .center) {
                    if isSelected {
                        Image(asset: Asset.Images.checkIcon)
                    }
                }
        }
        .padding(.top, 14)
    }
}

#Preview {
    PriceButton(title: "10 GB", price: "15 $", isSelected: true)
}
