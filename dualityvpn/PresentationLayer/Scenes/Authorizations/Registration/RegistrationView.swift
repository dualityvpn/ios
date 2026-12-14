import SwiftUI

struct RegistrationView: View {
    
    private enum FocusedField {
        case username, password, confirmPassword
    }
    
    @ObservedObject var viewModel: RegistrationViewModel
    @Binding var isShowing: Bool
    @FocusState private var focusedField: FocusedField?
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                Spacer.fixedHeight(8)
                header
                Spacer.fixedHeight(102)
                fields
            }
            .overlay {
                if viewModel.isLoading {
                    LoadingView()
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 1), value: viewModel.isLoading)
                }
            }
            Spacer()
            HStack(spacing: 4) {
                OneText(text: Loc.SignUp.Account.prompt, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                Button {
                    isShowing.toggle()
                } label: {
                    OneText(text: Loc.SignUp.Account.signIn, style: .openSansSemiBold)
                        .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                }
                .macOSButtonModifier()
            }
            .padding(.bottom, 24)
            OneButton(text: Loc.SignUp.titleButton, disabled: viewModel.isSignUPButtonDisabled, style: .white) {
                focusedField = nil
                viewModel.didTapSignIn()
            }
            .padding(.horizontal)
        }
#if os(iOS)
        .whiteBackButton()
#else
        .navigationTitle(Loc.SignUp.Registration.welcome)
        .padding(.bottom)
#endif
        .gradientBackground(image: Asset.Images.authorizationBackground.swiftUIImage)
        .ignoresSafeArea(.keyboard)
        .allowsHitTesting(!viewModel.isLoading)
        .onTapGesture {
            focusDisabled()
        }
        .onDisappear {
            focusDisabled()
        }
        .simultaneousGesture(
            DragGesture()
                .onChanged({ gesture in
                    if gesture.translation.height > 20 {
                        focusDisabled()
                    }
                })
        )
    }
    
    var header: some View {
        VStack {
            Spacer.fixedHeight(8)
            OneText(text: Loc.SignUp.Registration.welcome, style: .headerXLSemiBold)
                .foregroundColor(Asset.TextColor.white.swiftUIColor)
            
            OneText(text: Loc.SignUp.subtitle, style: .openSansSemiBold)
                .foregroundColor(Asset.TextColor.white.swiftUIColor)
        }
        .padding(.horizontal, 16)
    }
    
    var fields: some View {
        VStack(alignment:.leading, spacing: 12) {
            OneField(viewModel: viewModel.emailViewModel)
                .focused($focusedField, equals: .username)
                .onSubmit {
                    focusedField = .password
                }
            OneField(viewModel: viewModel.passwordViewModel)
                .focused($focusedField, equals: .password)
                .onSubmit {
                    focusedField = .confirmPassword
                }
            OneField(viewModel: viewModel.passwordConfirmationViewModel)
                .focused($focusedField, equals: .confirmPassword)
                .onSubmit {
                    focusedField = .none
                }
            
            CheckboxDescriptionView(viewModel: viewModel.tocViewModel)
                .padding(.top, 4)
            CheckboxDescriptionView(viewModel: viewModel.privacyPolicyViewModel)
            CheckboxDescriptionView(viewModel: viewModel.bandwidthViewModel)
        }.padding(.horizontal, 16)
    }
    
    private func focusDisabled() {
        focusedField = nil
    }
}

struct SignUpView_Previews: PreviewProvider {
    static var previews: some View {
        PresentationDI.shared.registrationView(isShowing: .init(const: true))
    }
}
