
import SwiftUI

struct BiometricSignInView: View {
    
    @ObservedObject var viewModel: BiometrictSignInViewModel
    
    var body: some View {
        HStack(alignment: .center) {
            Spacer()
            content
            Spacer()
        }
    }
    
    var content: some View {
        VStack(spacing: 0) {
            Spacer.fixedHeight(102)
            LogoView()
            Spacer()
            Button(action: {
                viewModel.tapLogin()
            }) {
                Image(systemName: viewModel.getBiometricType())
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(Asset.TextColor.textPrimary.swiftUIColor)
            }
            .frame(width: 66, height: 55)
            Spacer()
            
            OneButton(text: Loc.Biometric.ButtonTitle.logout, style: .black) {
                viewModel.tapLogout()
            }
            .frame(width: 160)
            Spacer.fixedHeight(31)
        }
    }
}

#Preview {
    PresentationDI.shared.biometricSignIn()
}
