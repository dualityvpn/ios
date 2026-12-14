import SwiftUI

struct SignInView: View {
    
    private enum FocusedField {
        case username, password
    }
    
    @ObservedObject var viewModel: SignInViewModel
    
    @State var isShowingSignUp = false
    @State var isShowingRecoverPassword = false
    @FocusState private var focusedField: FocusedField?
    
    init(viewModel: SignInViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                content
            }
            .ignoresSafeArea(.keyboard)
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
            .gradientBackground(image: Asset.Images.authorizationBackground.swiftUIImage)
        }
    }
    
    var content: some View {
        VStack(spacing: 0) {
            logos
            Group {
                Spacer.fixedHeight(40)
                fields
                Spacer.fixedHeight(16)
                forgotPassword
                Spacer.fixedHeight(40)
                OneButton(text: Loc.SignIn.titleButton, disabled: viewModel.isLoginButtonDisabled, style: .white) {
                    focusDisabled()
                    viewModel.didTapSignIn()
                }.padding(.horizontal, 16)
                Spacer.fixedHeight(8)
            }
            seperator
                .padding(.vertical, 49)
            VStack(spacing: 8) {
                AuthorizationButton(type: .continue, method: .apple) {
                    viewModel.signInWithApple()
                }
                AuthorizationButton(type: .continue, method: .google) {
                    viewModel.signInWithGoogle()
                }
            }
            
            signUp
                .padding(.top, 16)
        }
        .navigationDestination(isPresented: $isShowingSignUp) {
            PresentationDI.shared.registrationView(isShowing: $isShowingSignUp)
        }
        .navigationDestination(isPresented: $isShowingRecoverPassword) {
            PresentationDI.shared.recoverAccout(isShowing: $isShowingRecoverPassword)
        }
        .overlay {
            if viewModel.isLoading {
                LoadingView()
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 1), value: viewModel.isLoading)
            }
        }
        .alert("Sign In Error", isPresented: $viewModel.showError) {
            Button("OK") {
                viewModel.dismissError()
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }
    
    var logos: some View {
        VStack {
            Spacer.fixedHeight(16)
            OneText(text: Loc.SignIn.welcome, style: .headerXLSemiBold)
                .foregroundColor(Asset.TextColor.white.swiftUIColor)
            OneText(text: Loc.SignIn.Welcome.subtitle, style: .openSansSemiBold)
                .foregroundColor(Asset.TextColor.white.swiftUIColor)
        }
    }
    
    var fields: some View {
        VStack(spacing: 12) {
            OneField(viewModel: viewModel.usernameViewModel)
                .focused($focusedField, equals: .username)
                .onSubmit {
                    focusedField = .password
                }
            OneField(viewModel: viewModel.passwordViewModel)
                .focused($focusedField, equals: .password)
                .onSubmit {
                    focusDisabled()
                }
        }
        .padding(.horizontal, 16)
    }
    
    var forgotPassword: some View {
        Button {
            isShowingRecoverPassword.toggle()
        } label: {
            OneText(text: Loc.SignIn.forgotPassword, style: .openSansSemiBold)
                .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
        }
        .buttonStyle(.plain)
    }
    
    var seperator: some View {
        HStack(spacing: 0) {
            OneSeparatorView(color: Asset.BackgroundColor.whitePrimary.swiftUIColor)
            
            OneText(text: Loc.SigIn.or, style: .openSansSemiBold)
                .padding(.horizontal, 20)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            
            OneSeparatorView(color: Asset.BackgroundColor.whitePrimary.swiftUIColor)
        }
        .padding(.horizontal)
    }
    
    var signUp: some View {
        HStack(spacing: 4) {
            OneText(text: Loc.SignIn.NoAccount.prompt, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
            Button {
                isShowingSignUp.toggle()
            } label: {
                OneText(text: Loc.SignIn.NoAccount.signUp, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            }
            .macOSButtonModifier()
        }
    }
    
    private func focusDisabled() {
        focusedField = nil
    }
}

struct SignInView_Previews: PreviewProvider {
    static var previews: some View {
        SignInView(
            viewModel: .init(
                authorizationRepository: ServicesDI.shared.authorisationRepository,
                biometricService: ServicesDI.shared.biometricService,
                socialAuthService: ServicesDI.shared.socialAuthService
            )
        )
    }
}
