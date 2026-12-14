import SwiftUI

struct ChangeEmailView: View {
    @ObservedObject var viewModel: ChangeEmailViewModel
    @Environment(\.dismiss) var dismiss
        
    var body: some View {
        VStack(alignment: .leading) {
            Spacer.fixedHeight(24)
            OneField(viewModel: viewModel.emailViewModel, style: .dark)
            Spacer.fixedHeight(12)
            OneField(viewModel: viewModel.emailPasswordConfirmationViewModel, style: .dark)
            Spacer()
            OneButton(text: Loc.Common.update, disabled: viewModel.isUpdateButtonDisabled, style: .black) {
                DualityAppUtilites.endEditing()
                viewModel.didTapUpdateEmail()
            }
    #if os(macOS)
            .padding(.bottom)
    #endif
        }
        .padding(.horizontal, 16)
        .navigationTitle(Loc.ChangeEmail.title)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif      
        .alertView(
            isShowing: $viewModel.didChangeEmailSuccess,
            title: Loc.ChangeEmail.Alert.EmailHadChanged.title,
            buttons: [
                .done { dismiss.callAsFunction() }
            ]
        )
    }
}

struct ChangeEmailView_Previews: PreviewProvider {
    static var previews: some View {
        ChangeEmailView(viewModel: .init(profileService: ServicesDI.shared.profileService))
    }
}
