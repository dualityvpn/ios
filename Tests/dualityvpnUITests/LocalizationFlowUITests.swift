import XCTest

/// Flow 8 — Localization sweep.
///
/// Launches the app in en / de / ru / ja (via the `-AppleLanguages` launch
/// argument, which drives `Locale.preferredLanguages` → the app's
/// `detectSystemLanguage()` on a first launch) and captures the welcome and
/// dashboard in each locale. The screenshots carry a locale tag in their
/// names, so English text left in a non-English run can be spotted.
///
/// Each locale registers a fresh account so the dashboard is reachable in that
/// language; the welcome screen is captured first (pre-auth).
final class LocalizationFlowUITests: E2EBase {

    override func setUpWithError() throws {
        try super.setUpWithError()
        continueAfterFailure = true
    }

    func testLocalizationSweep() throws {
        sweep(locale: "en", index: 1)
        sweep(locale: "de", index: 2)
        sweep(locale: "ru", index: 3)
        sweep(locale: "ja", index: 4)
    }

    private func sweep(locale: String, index: Int) {
        step("locale_\(locale)") {
            // Fresh app instance per locale with the language forced.
            app = XCUIApplication()
            app.launchArguments += ["--e2e-disable-password-autofill",
                                    "-AppleLanguages", "(\(locale))",
                                    "-AppleLocale", locale]
            app.launchEnvironment["E2E_DISABLE_PASSWORD_AUTOFILL"] = "1"
            app.launch()
            dismissSystemAlertIfPresent(timeout: 4)
            pump(2)
            // Welcome screen in this locale (pre-auth). Slug prefix is a 2-digit
            // `<index><n>` (e.g. locale 1 → 10/11/12) so the exporter's `\d{2}_`
            // filter keeps them.
            snap("\(index)0_welcome__\(locale)")

            // Register a fresh account to reach the dashboard in this locale.
            // Fresh email per locale to avoid collisions.
            let localEmail = E2EMailbox.address(tag: "l10n\(locale)\(Int(Date().timeIntervalSince1970) % 100000)")
            let localPw = "E2e-\(UUID().uuidString.prefix(10))"
            if registerFresh(email: localEmail, password: localPw) {
                snap("\(index)1_dashboard__\(locale)")
                // Subscriptions in this locale.
                let premium = app.buttons.matching(
                    NSPredicate(format: "label CONTAINS[c] 'premium'")).firstMatch
                if premium.waitForExistence(timeout: 4) {
                    premium.tap(); pump(2)
                    snap("\(index)2_subscriptions__\(locale)")
                }
            }
            app.terminate()
        }
    }

    /// Localized-tolerant registration: navigates by field position and the
    /// enabled Sign-Up CTA rather than English labels (labels differ per locale).
    private func registerFresh(email: String, password: String) -> Bool {
        // Sign-up link is the last button on the SignIn screen; but its label is
        // localized. Try the English label, else tap the bottom-most button.
        var signUp = app.buttons["Sign up"]
        if !signUp.waitForExistence(timeout: 12) {
            // Bottom-most tappable button on the welcome screen.
            let all = app.buttons.allElementsBoundByIndex.filter { $0.isHittable }
            guard let bottom = all.max(by: { $0.frame.minY < $1.frame.minY }) else { return false }
            signUp = bottom
        }
        signUp.tap()

        let emailField = app.textFields.firstMatch
        guard emailField.waitForExistence(timeout: 10) else { return false }
        emailField.tap(); emailField.typeText(email)
        let pw = app.textFields.element(boundBy: 1)
        guard pw.waitForExistence(timeout: 5) else { return false }
        pw.tap(); pw.typeText(password)
        let confirm = app.textFields.element(boundBy: 2)
        guard confirm.waitForExistence(timeout: 5) else { return false }
        confirm.tap(); confirm.typeText(password)

        // Blur keyboard so the checkboxes + CTA are hittable.
        dismissKeyboard()
        tapAgreementCheckboxes()

        // The submit button is the enabled full-width CTA; try English first.
        var submit = app.buttons["Sign Up"]
        if !(submit.exists && submit.isEnabled) {
            let enabled = app.buttons.allElementsBoundByIndex.filter { $0.isEnabled && $0.isHittable && $0.frame.width > 200 }
            guard let cta = enabled.max(by: { $0.frame.minY < $1.frame.minY }) else { return false }
            submit = cta
        }
        submit.tap()
        return waitForDashboard(timeout: 90)
    }
}
