import SwiftUI

struct OneAlertButtonModel: Identifiable {
    enum Style {
        case primary
        case cancel
    }
    var id: String { title }
    
    let title: String
    let style: Style
    let onTap: () -> Void
    
    var buttonStyle: OneButton.Style {
        switch style {
        case .primary:
            return .blue
        case .cancel:
            return .large
        }
    }
    
    static var cancel: OneAlertButtonModel {
        .init(title: Loc.Common.cancel, style: .cancel, onTap: { })
    }
    
    static func done(onTap: @escaping () -> Void) -> OneAlertButtonModel {
        .init(title: Loc.Common.done, style: .cancel, onTap: onTap)
    }
}

struct OneAlert: View {
    
    init(title: String, description: String? = nil, buttons: [OneAlertButtonModel], isShowing: Binding<Bool>, needCloseOnTap: Bool = true) {
        self.title = title
        self.description = description
        self.buttons = buttons
        self.needCloseOnTap = needCloseOnTap
        _isShowing = isShowing
    }
    
    private let title: String
    private let description: String?
    private let buttons: [OneAlertButtonModel]
    private let needCloseOnTap: Bool
    
    @Binding var isShowing: Bool
    
    var edgeTransition: AnyTransition = .move(edge: .leading)
    var body: some View {
        ZStack(alignment: .center) {
            if (isShowing) {
                Asset.BackgroundColor.blackPrimary.swiftUIColor
                    .opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        if needCloseOnTap {
                            isShowing.toggle()
                        }
                    }
                cover
                    .transition(edgeTransition)
                    .animation(.spring, value: isShowing)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea()
    }
    
    var cover: some View {
        VStack(spacing: 0) {
            OneText(text: title, style: .openSansSemiBold)
                .multilineTextAlignment(.center)
                .frame(alignment: .center)
                .foregroundStyle( Asset.TextColor.textPrimary.swiftUIColor)
            
            if let description {
                OneText(text: description, style: .captureRegular)
                    .multilineTextAlignment(.center)
                    .frame(alignment: .center)
                    .foregroundStyle( Asset.TextColor.textPrimary.swiftUIColor)
                    .padding(.top, 8)
            }
            
            Spacer.fixedHeight(16)
            ForEach(buttons) { button in
                OneButton(text: button.title, style: button.buttonStyle) {
                    button.onTap()
                    if needCloseOnTap {
                        isShowing.toggle()
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .padding()
        .background(Asset.BackgroundColor.gray.swiftUIColor)
        .cornerRadius(16)
        .padding(.horizontal, 60)
        
    }
}

#Preview {
    OneAlert(
        title: "Do you really want to disconnect VPN?",
        buttons: [
            .init(title: "Disconnect", style: .primary, onTap: { }),
            .init(title: "Cancel", style: .cancel, onTap: {})
        ],
        isShowing: .init(const: true)
    )
}
