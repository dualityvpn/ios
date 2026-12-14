import SwiftUI

struct ChangePasswordView: View {
    @ObservedObject var viewModel: ChangePasswordViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(alignment: .leading) {
            Spacer.fixedHeight(24)
            OneField(viewModel: viewModel.currentPasswordField, style: .dark)
            Spacer.fixedHeight(12)
            OneField(viewModel: viewModel.newPasswordField, style: .dark)
            Spacer.fixedHeight(12)
            OneField(viewModel: viewModel.confirmPasswordField, style: .dark)
            Spacer()
            OneButton(text: Loc.Common.update, disabled: viewModel.isUpdateButtonDisabled, style: .black) {
                viewModel.didTapUpdatePassword()
            }
            #if os(macOS)
            .padding(.bottom)
            #endif
        }
        .padding(.horizontal, 16)
        .navigationTitle(Loc.ChangePassword.title)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .alertView(
            isShowing: $viewModel.didUpdatePasswordSuccess,
            title: Loc.ChangePassword.Alert.PasswordHadChanged.title,
            buttons: [
                .done { dismiss.callAsFunction() }
            ]
        )
    }
}

struct ChangePasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ChangePasswordView(viewModel: ChangePasswordViewModel(profileService: ServicesDI.shared.profileService, biometricService: ServicesDI.shared.biometricService))
    }
}
