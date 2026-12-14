import SwiftUI

struct AuthorizationButton: View {
    
    let type: AuthorizationType
    let method: AuthorizationMethod
    let action: () -> Void
    
    var body: some View {
        Button  {
            action()
        } label: {
            HStack(alignment: .center, spacing: 10) {
                method.icon.swiftUIImage
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                OneText(text: title, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .padding(.horizontal, 16)
            .background {
                ZStack {
                    Asset.BackgroundColor.glassDark.swiftUIColor
                        .opacity(0.4)
                    BlurView(radius: 6)
                }
            }
            .cornerRadius(20)
        }
        .macOSButtonModifier()
        .padding(.horizontal, 16)

    }
    
    private var title: String {
        switch type {
        case .signUp:
            method.signUpTitle
        case .continue:
            Loc.SigIn.continue + " " + method.name
        }
    }

    enum AuthorizationType {
        case signUp, `continue`
    }
    
    enum AuthorizationMethod {
        case email, apple, google
        
        var icon: ImageAsset {
            switch self {
            case .email:
                Asset.Images.emailIcon
            case .apple:
                Asset.Images.appleIcon
            case .google:
                Asset.Images.googleIcon
            }
        }
        var name: String {
            switch self {
            case .email:
                Loc.Common.email
            case .apple:
                Loc.Common.apple
            case .google:
                Loc.Common.google
            }
        }
        var signUpTitle: String {
            switch self {
            case .email:
                Loc.SignUp.withEmail
            case .apple:
                Loc.SignUp.withApple
            case .google:
                Loc.SignUp.withGoogle
            }
        }
    }
    
}

#Preview {
    AuthorizationButton(type: .continue, method: .apple) {}
}
