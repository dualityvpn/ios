import SwiftUI

struct SignUpView: View {

    @State var isShowingRegistration = false
    @State var isShowingAuthorization = false
    @ObservedObject var viewModel: SignUpViewModel
    var body: some View {
        content
            .navigationDestination(isPresented: $isShowingRegistration) {
                PresentationDI.shared.registrationView(isShowing: $isShowingRegistration)
            }
            .navigationDestination(isPresented: $isShowingAuthorization) {
                PresentationDI.shared.signIn()
            }
            .gradientBackground(image: Asset.Images.authorizationBackground.swiftUIImage)
            .overlay {
                if viewModel.isLoading {
                    LoadingView()
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 1), value: viewModel.isLoading)
                }
            }
            .alert("Sign Up Error", isPresented: $viewModel.showError) {
                Button("OK") {
                    viewModel.dismissError()
                }
            } message: {
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                }
            }
    }

    var content: some View {
        VStack(spacing: 0) {
            logos
            Spacer()
                VStack(spacing: 8) {
                    AuthorizationButton(type: .signUp, method: .email) {
                        isShowingRegistration.toggle()
                    }
                    AuthorizationButton(type: .signUp, method: .apple) {
                        viewModel.signUpWithApple()
                    }
                    AuthorizationButton(type: .signUp, method: .google) {
                        viewModel.signUpWithGoogle()
                    }
                }
                .padding(.horizontal)
            logIn
                .padding(.top, 24)
            Spacer()
        }
    }
    var logos: some View {
        VStack {
            Spacer.fixedHeight(40)
            OneText(text: Loc.SignUp.welcome, style: .headerXLSemiBold)
            OneText(text: Loc.SignUp.subtitle, style: .openSansSemiBold)
        }
        .foregroundColor(Asset.TextColor.white.swiftUIColor)
    }

    var logIn: some View {
        HStack(spacing: 4) {
            OneText(text: Loc.SignUp.Account.prompt, style: .openSansSemiBold)
                .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
            Button {
                isShowingAuthorization.toggle()
            } label: {
                OneText(text: Loc.SignUp.Account.signIn, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
            }
            .macOSButtonModifier()
        }
    }
}

