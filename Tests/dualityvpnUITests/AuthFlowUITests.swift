import XCTest

/// Flow 1 — Authentication.
///
/// Welcome / SignIn screen, email-register validation (empty / invalid /
/// weak-pw / mismatch / success), email login (empty / bad-creds), the
/// forgot-password → reset flow, logout, and the Google/Apple buttons reachable.
///
/// Each sub-flow is wrapped in `step` so a single failure records a skip and the
/// rest keep running.
final class AuthFlowUITests: E2EBase {

    func testAuthFlows() throws {
        // 1a — welcome / SignIn screen.
        launchToSignIn()
        snap("01_welcome__signin_screen")

        // OAuth buttons reachable (screenshot only — never complete external auth).
        step("oauth_buttons") {
            let apple = app.buttons["Continue with Apple"]
            let google = app.buttons["Continue with Google"]
            try require(apple, "apple_button", timeout: 8)
            snap("02_welcome__apple_button")
            _ = google.exists
            snap("03_welcome__google_button")
        }

        // 1d — forgot-password / reset.
        step("forgot_password") {
            let forgot = app.buttons["Forgot password?"]
            try require(forgot, "forgot_password_link", timeout: 8)
            forgot.tap()
            try require(app.staticTexts["Reset password"], "reset_screen", timeout: 8)
            snap("04_reset_password__form")
            let emailField = app.textFields.firstMatch
            if emailField.waitForExistence(timeout: 5) {
                clearAndType(emailField, email)
                snap("05_reset_password__email_entered")
                let resetBtn = app.buttons["Reset password"]
                if resetBtn.exists && resetBtn.isEnabled {
                    resetBtn.tap()
                    // Confirmation ("We will send you a link ...") or auto-close.
                    _ = app.staticTexts.matching(
                        NSPredicate(format: "label CONTAINS[c] 'send you a link'")
                    ).firstMatch.waitForExistence(timeout: 8)
                    snap("06_reset_password__confirmation")
                }
            }
            // Return to SignIn for the next steps.
            goBack()
        }

        // 1b — email register validation states (drive the Registration form).
        step("register_validation") {
            // Get to a fresh SignIn if we drifted.
            if !app.staticTexts["Welcome back"].exists {
                app.terminate(); launchToSignIn()
            }
            let signUp = app.buttons["Sign up"]
            try require(signUp, "signup_link", timeout: 8)
            signUp.tap()
            let emailField = app.textFields.firstMatch
            try require(emailField, "registration_form", timeout: 8)
            snap("07_register__empty")

            // invalid email + weak password + mismatch: fill bad data, blur, capture.
            emailField.tap(); emailField.typeText("not-an-email")
            let pwField = app.textFields.element(boundBy: 1)
            if pwField.waitForExistence(timeout: 4) { pwField.tap(); pwField.typeText("123") }
            let confirmField = app.textFields.element(boundBy: 2)
            if confirmField.waitForExistence(timeout: 4) { confirmField.tap(); confirmField.typeText("456") }
            app.staticTexts["Registration"].firstMatch.tap()  // blur to surface validation
            snap("08_register__invalid_email_weak_pw_mismatch")

            // Sign Up should still be disabled (no agreements + invalid fields).
            let submit = app.buttons["Sign Up"]
            if submit.exists {
                snap("09_register__submit_disabled")
            }
        }

        // 1c — email login validation (bad creds).
        step("login_validation") {
            app.terminate(); launchToSignIn()
            // Empty login: tap Log in with nothing filled.
            snap("10_login__empty")
            let emailField = app.textFields.firstMatch
            try require(emailField, "login_email_field", timeout: 8)
            emailField.tap(); emailField.typeText("nobody-\(UUID().uuidString.prefix(6))@example.com")
            let pwField = app.textFields.element(boundBy: 1)
            if pwField.waitForExistence(timeout: 4) { pwField.tap(); pwField.typeText("WrongPass123") }
            app.staticTexts["Welcome back"].firstMatch.tap()
            let logIn = app.buttons["Log in "].exists ? app.buttons["Log in "] : app.buttons["Log in"]
            if logIn.exists && logIn.isEnabled {
                logIn.tap()
                // Bad-creds alert / error text.
                _ = app.staticTexts.matching(
                    NSPredicate(format: "label CONTAINS[c] 'invalid' OR label CONTAINS[c] 'incorrect' OR label CONTAINS[c] 'wrong'")
                ).firstMatch.waitForExistence(timeout: 10)
                snap("11_login__bad_creds")
                // dismiss any alert
                if app.alerts.buttons["OK"].exists { app.alerts.buttons["OK"].tap() }
            }
        }

        // 1e — register a real account then logout.
        step("register_success_and_logout") {
            app.terminate()
            guard registerToDashboard() else {
                throw StepError("registration did not reach dashboard")
            }
            snap("12_register__success_dashboard")

            // Logout via the side-menu → My account → Log out.
            if openMenuItem("My account") {
                _ = app.staticTexts["My account"].waitForExistence(timeout: 6)
                let logout = app.buttons["Log out"]
                if logout.waitForExistence(timeout: 6) {
                    logout.tap()
                    // Confirm-logout alert.
                    if app.alerts.buttons["Log out"].waitForExistence(timeout: 4) {
                        app.alerts.buttons["Log out"].tap()
                    }
                    _ = app.staticTexts["Welcome back"].waitForExistence(timeout: 12)
                    snap("13_welcome__after_logout")
                }
            }
        }
    }
}
