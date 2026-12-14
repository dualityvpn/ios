import SwiftUI

struct OneField: View {
    
    enum TextFieldStyle {
        case dark, light
        
        var color: Color {
            switch self {
            case .dark:
                return Asset.BackgroundColor.blackPrimary.swiftUIColor
            case .light:
                return Asset.BackgroundColor.whitePrimary.swiftUIColor
            }
        }
        
    }
    
    
    init(viewModel: OneFieldViewModel, style: TextFieldStyle = .light) {
        self.viewModel = viewModel
        self.style = style
    }
    
    @ObservedObject var viewModel: OneFieldViewModel
    @FocusState var isFocused: Bool
    
    var style: TextFieldStyle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            textField
            if let error = viewModel.error, !error.isEmpty {
                OneText(text: error, style: .captureRegular)
                    .foregroundColor(Asset.TextColor.red.swiftUIColor)
            } else {
                EmptyView()
            }
        }
    }
    
    var textField: some View {
        Group {
            Group {
                if viewModel.isSecured {
                    securityField
                } else {
                    TextField("", text: $viewModel.text)
                        .textContentType(viewModel.getContentType())
                        .font(OneStyle.bodyRegular.font)
                }
            }
            .foregroundColor(style.color)
            .tint(style.color)
            .focused($isFocused)
            .textFieldStyle(.plain)
#if os(iOS)
            .textInputAutocapitalization(.never)
#endif
            .placeholder(when: viewModel.text.isEmpty, placeholder: {
                OneText(text: viewModel.placeholder, style: .bodyRegular)
                    .foregroundColor(Asset.TextColor.grayNew.swiftUIColor)
            })
        }
#if os(iOS)
        .keyboardType(viewModel.keyboardType)
#endif
        .frame(height: 50)
        .padding(.horizontal, 16)
        .background {
            switch style {
            case .dark:
                if isFocused {
                    Asset.BackgroundColor.gray1.swiftUIColor
                }
            case .light:
                if !viewModel.text.isEmpty {
                    ZStack {
                        Asset.BackgroundColor.whitePrimary.swiftUIColor
                            .opacity(0.05)
                        BlurView(radius: 3)
                    }
                }
            }
        }
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(overlayColor, lineWidth: 1)
        )
        .onChange(of: viewModel.text) { newValue in
            viewModel.textValidation(text: newValue)
        }
    }
    
    var overlayColor: Color {
        if viewModel.error?.isEmpty ?? true {
            return style.color
        } else {
            return Asset.TextColor.red.swiftUIColor
        }
    }
    
    var securityField: some View {
        HStack {
            if viewModel.showingPassword {
                TextField("", text: $viewModel.text)
                    .textContentType(viewModel.getContentType())
            } else {
                SecureField("", text: $viewModel.text)
                    .textContentType(viewModel.getContentType())
            }
            Button {
                withAnimation(nil) {
                    viewModel.showingPassword.toggle()
                }
            } label: {
                if !viewModel.text.isEmpty {
                    Group {
                        if viewModel.showingPassword {
                            Asset.Images.eyeSlash.swiftUIImage
                                .renderingMode(.template)
                                .foregroundStyle(style.color)
                        } else {
                            Asset.Images.eye.swiftUIImage
                                .renderingMode(.template)
                                .foregroundStyle(style.color)
                        }
                    }
                    .frame(width: 30, height: 30)
                }
            }
            .macOSButtonModifier()
        }
    }
}

#if os(iOS)
struct OneField_Previews: PreviewProvider {
    static var previews: some View {
        OneField(
            viewModel: .init(
                placeholder: Loc.Fields.Email.title,
                keyboardType: .emailAddress,
                isSecured: false,
                onChangeText: { _ in }
            )
        )
        .padding()
    }
}
#endif

enum TextValidationError: Error, CustomStringConvertible, LocalizedError {
    case emailEmpty
    case emailRegexFailed
    case passwordLowPrivacy
    case passwordsDontMatch
    case passwordIsEmpty
    case passwordTooLong
    
    var description: String {
        switch self {
        case .emailEmpty:
            return Loc.FieldsErrors.Email.isEmpty
        case .emailRegexFailed:
            return Loc.FieldsErrors.Email.regexFailed
        case .passwordLowPrivacy:
            return Loc.FieldsErrors.Password.tooLowPrivacy
        case .passwordsDontMatch:
            return Loc.FieldsErrors.Password.passwordsDontMatch
        case .passwordIsEmpty:
            return Loc.FieldsErrors.Password.isEmpty
        case .passwordTooLong:
            return Loc.FieldsErrors.Password.tooLong
        }
    }
    
    var errorDescription: String? {
        return description
    }
}

enum TextFieldType {
    case standart
    case email
    case loginEmail
    case password
    case confirmPassword
}
