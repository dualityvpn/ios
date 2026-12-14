import SwiftUI
#if os(macOS)
import AppKit
#endif


final class OneFieldViewModel: ObservableObject {
    
#if os(macOS)
    internal init(
        placeholder: String,
        isSecured: Bool = false,
        error: String? = nil,
        type: TextFieldType = .standart,
        isNewPassword: Bool = false,
        onChangeText: ((String) -> Void)? = nil
    ) {
        self.placeholder = placeholder
        self.onChangeText = onChangeText
        self.type = type
        self.isNewPassword = isNewPassword
        self.isSecured = isSecured
        self.error = error
        setupContentType()
    }
    
    @Published var text = ""
    let placeholder: String
    let isSecured: Bool
    let onChangeText: ((String) -> Void)?
    let type: TextFieldType
    @Published var showingPassword = false
    @Published var error: String?
    private var contentType: NSTextContentType? = .none
    private var isNewPassword: Bool
    
#elseif os(iOS)
    internal init(
        placeholder: String,
        keyboardType: UIKeyboardType = .default,
        isSecured: Bool = false,
        error: String? = nil,
        type: TextFieldType = .standart,
        isNewPassword: Bool = false,
        onChangeText: ((String) -> Void)? = nil
    ) {
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        self.onChangeText = onChangeText
        self.type = type
        self.isSecured = isSecured
        self.error = error
        self.isNewPassword = isNewPassword
        setupContentType()
    }
    
    @Published var text = ""
    // E2E runs start with passwords visible: the "Automatic Strong Password"
    // AutoFill cover only attaches to SecureField, and it swallows synthetic
    // keystrokes from XCUITest (see dualityvpnUITests).
    @Published var showingPassword = OneFieldViewModel.isE2EPasswordAutofillDisabled
    @Published var error: String?

    /// True only for UI-test launches (see dualityvpnUITests).
    static let isE2EPasswordAutofillDisabled =
        ProcessInfo.processInfo.arguments.contains("--e2e-disable-password-autofill")
        || ProcessInfo.processInfo.environment["E2E_DISABLE_PASSWORD_AUTOFILL"] == "1"
    let placeholder: String
    let keyboardType: UIKeyboardType
    let isSecured: Bool
    let onChangeText: ((String) -> Void)?
    let type: TextFieldType
    
    private let isNewPassword: Bool
    private var contentType: UITextContentType? = .none
#endif
    
    func textValidation(text: String) {
        self.text = text
        switch type {
        case .standart:
            error = nil
            onChangeText?(text)
            break
        case .email:
            makeEmailValidation()
            onChangeText?(text)
        case .loginEmail:
            error = nil
            onChangeText?(text)
        case .password:
            makePasswordValidation()
            onChangeText?(text)
        case .confirmPassword:
            onChangeText?(text)
            break
        }
    }
    
    func makeConfirmPasswordValidation(password: String?) {
        
        guard let password = password  else { return }
        
        let passwordConfirmation = text
        
        if passwordConfirmation != password && passwordConfirmation.count > 0 {
            error = TextValidationError.passwordsDontMatch.description
        } else {
            error = nil
        }
    }
    
#if os(macOS)
    func getContentType() -> NSTextContentType? {
        return contentType
    }
#elseif os(iOS)
    func getContentType() -> UITextContentType? {
        return contentType
    }
#endif
    
    func emptyCheck() {
        let empty = text.count == 0
        switch type {
        case .standart:
            break
        case .email, .loginEmail:
            if empty {
                error = TextValidationError.emailEmpty.description
            }
        case .password, .confirmPassword:
            if empty {
                error = TextValidationError.passwordIsEmpty.description
            }
        }
    }
    
    private func makePasswordValidation() {
        let password = text
        
        if password.count < 8  {
            error = TextValidationError.passwordLowPrivacy.description
        } else if password.utf8.count > 72 {
            error = TextValidationError.passwordTooLong.description
        } else {
            error = nil
        }
        
    }
    
    private func makeEmailValidation() {
        let email = text
        
        if !email.isEmail {
            error = TextValidationError.emailRegexFailed.description
        } else {
            error = nil
        }
    }
    
    
#if os(macOS)
    private func setupContentType() {
        switch type {
        case .standart:
            contentType = .none
        case .email, .loginEmail:
            contentType = .username
        case .password, .confirmPassword :
            contentType = .password
        }
    }
#elseif os(iOS)
    private func setupContentType() {
        switch type {
        case .standart:
            contentType = .none
        case .email, .loginEmail:
            contentType = .username
        case .password, .confirmPassword:
            // UI tests can't type through the "Automatic Strong Password"
            // AutoFill cover view, so E2E runs opt out of the password
            // content type (see dualityvpnUITests).
            if OneFieldViewModel.isE2EPasswordAutofillDisabled {
                contentType = .none
            } else if isNewPassword {
                contentType = .newPassword
            } else {
                contentType = .password
            }
        }
    }
#endif
}



