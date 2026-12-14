import XCTest

/// Deterministic E2E flow (see docs/E2E_TESTING.md).
///
/// Cold launch -> SignIn -> email registration form ->
/// fill credentials -> accept agreements -> submit -> dashboard.
///
/// Screenshots are attached to the result bundle as `NN_slug`
/// (slug = expected state).
///
/// Credentials can be passed via TEST_RUNNER_E2E_EMAIL /
/// TEST_RUNNER_E2E_PASSWORD (xcodebuild strips the prefix). Fallbacks are
/// generated so the test also runs from Xcode directly.
final class RegistrationFlowUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    func testColdLaunchRegistrationToDashboard() throws {
        let env = ProcessInfo.processInfo.environment
        let email = env["E2E_EMAIL"] ?? E2EMailbox.address(tag: "xc\(Int(Date().timeIntervalSince1970) % 100_000)")
        let password = env["E2E_PASSWORD"] ?? "E2e-\(UUID().uuidString.prefix(12))"

        // Opt out of the .newPassword content type: the "Automatic Strong
        // Password" AutoFill cover view swallows typed text in secure fields.
        app.launchArguments += ["--e2e-disable-password-autofill"]
        app.launchEnvironment["E2E_DISABLE_PASSWORD_AUTOFILL"] = "1"
        app.launch()

        // Notification permission alert can pop right after cold launch.
        dismissSystemAlertIfPresent(timeout: 5)

        // 1 — sign-in (welcome) screen.
        let signUpLink = app.buttons["Sign up"]
        XCTAssertTrue(signUpLink.waitForExistence(timeout: 20), "Sign-in screen did not appear")
        snap("01_signin_welcome_screen")

        // 2 — "Sign up" navigates directly to the registration form
        // (email + password + confirm + 3 agreements).
        signUpLink.tap()
        let emailField = app.textFields.firstMatch
        XCTAssertTrue(emailField.waitForExistence(timeout: 10), "Registration form did not appear")
        snap("02_registration_form_empty")

        // 3 — fill credentials.
        emailField.tap()
        emailField.typeText(email)

        // Password fields render as plain text fields under the E2E launch
        // argument (a SecureField would summon the AutoFill password cover,
        // which swallows synthetic keystrokes).
        let passwordField = app.textFields.element(boundBy: 1)
        XCTAssertTrue(passwordField.waitForExistence(timeout: 5),
                      "Password field not found as plain text field — E2E autofill opt-out did not apply")
        passwordField.tap()
        passwordField.typeText(password)

        let confirmField = app.textFields.element(boundBy: 2)
        XCTAssertTrue(confirmField.waitForExistence(timeout: 5))
        confirmField.tap()
        confirmField.typeText(password)

        // Dismiss the keyboard so the bottom CTA and checkboxes are visible.
        app.staticTexts["Registration"].firstMatch.tap()
        snap("03_registration_form_filled")

        // 4 — accept the three agreements (ToC, privacy, bandwidth).
        tapAgreementCheckboxes()
        snap("04_agreements_checked")

        // 5 — submit.
        let submit = app.buttons["Sign Up"]
        XCTAssertTrue(submit.waitForExistence(timeout: 5), "Sign Up button not found")
        XCTAssertTrue(submit.isEnabled, "Sign Up button is still disabled after filling the form")
        submit.tap()

        // 6 — wait for the authorized dashboard. Swallow any system sheets
        // (save-password, notifications) that appear on the way.
        let dashboard = app.staticTexts["Disconnected"]
        var appeared = false
        let deadline = Date().addingTimeInterval(90)
        while Date() < deadline {
            if dashboard.exists { appeared = true; break }
            dismissSystemAlertIfPresent(timeout: 1)
            dismissSavePasswordSheetIfPresent()
            RunLoop.current.run(until: Date().addingTimeInterval(1))
        }
        snap("05_dashboard_after_registration")
        XCTAssertTrue(appeared, "Dashboard did not appear within 90s after registration (account: \(email))")
    }

    // MARK: - helpers

    /// Attach a full-screen PNG named `NN_slug` to the result bundle.
    private func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// The agreement checkboxes are icon-only SwiftUI buttons (checkIcon
    /// asset). Prefer the accessibility route; fall back to tapping just left
    /// of each "I agree with …" paragraph (16pt checkbox + 8pt spacing).
    private func tapAgreementCheckboxes() {
        let iconButtons = app.buttons.matching(NSPredicate(format: "label == 'checkIcon'"))
        if iconButtons.count >= 3 {
            for index in 0..<3 { iconButtons.element(boundBy: index).tap() }
            return
        }
        let paragraphs = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'I agree with'"))
        XCTAssertGreaterThanOrEqual(paragraphs.count, 3, "Could not locate the three agreement rows")
        for index in 0..<3 {
            let frame = paragraphs.element(boundBy: index).frame
            let point = CGPoint(x: frame.minX - 16, y: frame.minY + 8)
            app.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: point.x, dy: point.y))
                .tap()
        }
    }

    /// Dismiss springboard-level permission alerts (e.g. notifications).
    private func dismissSystemAlertIfPresent(timeout: TimeInterval) {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let alert = springboard.alerts.firstMatch
        guard alert.waitForExistence(timeout: timeout) else { return }
        for label in ["Allow", "OK", "Don’t Allow", "Don't Allow"] where alert.buttons[label].exists {
            alert.buttons[label].tap()
            return
        }
    }

    /// Dismiss the iOS "Save Password" sheet if AutoFill offers it.
    private func dismissSavePasswordSheetIfPresent() {
        let notNow = app.buttons["Not Now"]
        if notNow.exists { notNow.tap() }
    }
}
