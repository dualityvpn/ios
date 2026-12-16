import SwiftUI

struct OneButton: View {
    enum Style {
        case large
        case minimizedWhite
        case minimizedBlue
        case minimizedDark
        case mediumBlue
        case blue
        case red
        case black
        case smallBlack
        case smallBlue
        case white
    }
    
    init(
        text: String,
        isLoading: Binding<Bool> = .constant(false),
        disabled: Bool = false,
        image: Image? = nil,
        style: Style = .large,
        onTap: @escaping () -> Void
    ) {
        self.text = text
        self.style = style
        _isLoading = isLoading
        self.disabled = disabled
        self.image = image
        self.onTap = onTap
    }
    
    let text: String
    let style: Style
    var disabled: Bool = false
    @Binding var isLoading: Bool
    let image: Image?
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: 10) {
                OneText(text: text, style: style.font)
                    .foregroundColor(style.textColor.swiftUIColor)
                if let image {
                    image
                }
            }
            .frame(height: style.height)
            .frame(maxWidth: style.maxWidth)
            .padding(.horizontal, 12)
            .background {
                disabled ? Asset.TextColor.grayNew.swiftUIColor.opacity(style.backgroundOpacity) : style.background?.swiftUIColor.opacity(style.backgroundOpacity) ?? .clear
                    
            }
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(style.border?.swiftUIColor ?? .clear, lineWidth: 1)
            )
            
        }
        .allowsHitTesting(!disabled)
        .buttonStyle(.plain)
        .macOSButtonModifier()
    }
}

private extension OneButton.Style {
    
    var font: OneStyle {
        switch self {
        case .large, .blue, .black, .white:
            return .openSansSemiBold
        case .minimizedWhite, .minimizedBlue, .minimizedDark, .mediumBlue, .smallBlack, .smallBlue:
            return .openSansSemiBold12
        case .red:
            return .bodyRegular
        }
    }
    
    var height: CGFloat {
        switch self {
        case .large, .blue:
            return 36
        case .red:
            return 44
        case .minimizedWhite, .minimizedBlue, .minimizedDark, .mediumBlue:
            return 26
        case .black, .white:
            return 50
        case .smallBlack, .smallBlue:
            return 30
        }
    }
    var textColor: ColorAsset {
        switch self {
        case .blue, .minimizedBlue, .minimizedDark, .mediumBlue, .smallBlack, .smallBlue:
            return Asset.TextColor.white
        case .large:
            return Asset.TextColor.textGray
        case .minimizedWhite, .white:
            return Asset.TextColor.textPrimary
        case .black:
            return Asset.TextColor.white
        case .red:
            return Asset.TextColor.red
        }
    }
    
    var background: ColorAsset? {
        switch self {
        case .large, .minimizedWhite, .white:
            return Asset.BackgroundColor.whitePrimary
        case .minimizedBlue, .mediumBlue:
            return Asset.BackgroundColor.blueNew
        case .minimizedDark:
            return Asset.BackgroundColor.blackPrimary
        case .black, .smallBlack:
            return Asset.BackgroundColor.blackPrimary
        case .blue, .smallBlue:
            return Asset.BackgroundColor.blueNew
        case .red:
            return nil
        }
    }
    
    var backgroundOpacity: CGFloat {
        switch self {
        case .minimizedDark:
            return 0.3
        default:
            return 1
        }
    }
    
    var maxWidth: CGFloat? {
        switch self {
        case .large, .blue, .red, .black, .white, .smallBlack, .smallBlue:
            return .infinity
        case .minimizedWhite, .minimizedBlue, .minimizedDark:
            return 68
        case .mediumBlue:
            return 99
        }
    }
    
    var idealWidth: CGFloat? {
        switch self {
        case .large, .blue, .red, .black, .white, .smallBlack, .smallBlue:
            return .infinity
        case .minimizedWhite, .minimizedBlue, .minimizedDark, .mediumBlue:
            return 68
        }
    }
    
    var border: ColorAsset? {
        switch self {
        case .black, .blue, .minimizedWhite, .minimizedBlue, .minimizedDark, .white, .mediumBlue, .smallBlack, .smallBlue:
            return nil
        case .large:
            return Asset.TextColor.textGray
        case .red:
            return Asset.TextColor.red
        }
    }
}

struct OneButton_Previews: PreviewProvider {
    static var previews: some View {
        OneButton(text: "Amazing button", isLoading: .constant(true), onTap: { })
        OneButton(text: "Alert", isLoading: .constant(false), style: .blue, onTap: { })
    }
}
