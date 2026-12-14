import SwiftUI

struct RecoverAccountView: View {
    @ObservedObject var viewModel: RecoverAccountViewModel
    
    @Binding var isShowing: Bool
    @FocusState var focusedField: Bool
    
    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            ScrollView {
                header
                if viewModel.didSendEmailSuccess {
                    recoveredContent
                } else {
                    recoverContent
                }
            }
            .overlay {
                if viewModel.isLoading {
                    LoadingView()
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 1), value: viewModel.isLoading)
                }
            }
            .onChange(of: viewModel.closePublished) { newValue in
                if newValue {
                    isShowing.toggle()
                }
            }
            Spacer()
            OneButton(
                text: Loc.RecoverAccount.titleButton,
                disabled: viewModel.isResetButtonDisabled,
                style: .white) {
                    focusDisabled()
                    viewModel.didTapRecover()
                }
#if os(macOS)
                .padding(.bottom)
#endif
        }
#if os(iOS)
        .whiteBackButton()
#else
        .navigationTitle(Loc.RecoverAccount.welcome)
#endif
        .padding(.horizontal, 16)
        .gradientBackground(image: Asset.Images.authorizationBackground.swiftUIImage)
        .scrollDisabled(true)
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
    }
    
    var recoverContent: some View {
        Group {
            Spacer.fixedHeight(82)
            fields
        }
    }
    
    var recoveredContent: some View {
        VStack {
            Spacer.fixedHeight(150)
            EmptyView()
        }
    }
    
    var header: some View {
        VStack {
            Spacer.fixedHeight(8)
            OneText(text: Loc.RecoverAccount.welcome, style: .headerXLSemiBold)
                .foregroundColor(Asset.TextColor.white.swiftUIColor)
            
            OneText(text: viewModel.didSendEmailSuccess ? Loc.RecoverAccount.Success.title : Loc.RecoverAccount.prompt, style: .openSansSemiBold)
                .foregroundColor(Asset.TextColor.white.swiftUIColor)
                .multilineTextAlignment(.center)
        }
    }
    
    var fields: some View {
        OneField(viewModel: viewModel.emailViewModel)
            .focused($focusedField)
            .onSubmit {
                focusDisabled()
            }
    }
    
    private func focusDisabled() {
        focusedField = false
    }
}

struct RecoverAccountView_Previews: PreviewProvider {
    static var previews: some View {
        PresentationDI.shared.recoverAccout(isShowing: .constant(true))
    }
}
