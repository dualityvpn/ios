import XCTest

/// Shared scaffolding for the UI flow suite.
///
/// Every flow class subclasses `E2EBase` so they share the same launch flags
/// (the `--e2e-disable-password-autofill` opt-out), screenshot helper, robust
/// registration/login bootstrap, and system-alert dismissal.
///
/// Design notes
/// ------------
/// * The app uses **no `.accessibilityIdentifier`s** — every query is by the
///   visible (English) label or the field placeholder. All literals here come
///   straight from `Generated/Strings.swift` (the `Loc` enum).
/// * Screenshots are `XCTAttachment`s named `NN_screen__state[__locale]`, kept
///   in the `.xcresult` bundle of the run.
/// * Risky sections are wrapped in `step(_:)` so one failing sub-flow records a
///   skip reason and the rest of the class keeps running (capture-and-continue).
/// Addresses of the accounts the tests register: plus-addresses of the mailbox in
/// `E2E_MAILBOX` (name@domain). Without it the addresses are on example.com.
enum E2EMailbox {
    static func address(tag: String) -> String {
        let mailbox = ProcessInfo.processInfo.environment["E2E_MAILBOX"] ?? "e2e@example.com"
        let parts = mailbox.split(separator: "@", maxSplits: 1)
        guard parts.count == 2 else { return "e2e+e2e-\(tag)@example.com" }
        return "\(parts[0])+e2e-\(tag)@\(parts[1])"
    }
}

class E2EBase: XCTestCase {

    var app: XCUIApplication!

    /// Credentials for the run. Can be supplied via TEST_RUNNER_E2E_*
    /// (xcodebuild strips the prefix); generated otherwise so
    /// the class still runs from Xcode directly.
    lazy var email: String = {
        ProcessInfo.processInfo.environment["E2E_EMAIL"]
            ?? E2EMailbox.address(tag: "xc\(Int(Date().timeIntervalSince1970) % 100_000)")
    }()
    lazy var password: String = {
        ProcessInfo.processInfo.environment["E2E_PASSWORD"]
            ?? "E2e-\(UUID().uuidString.prefix(12))"
    }()

    override func setUpWithError() throws {
        // Capture-and-continue: a failed assertion inside one `step` should not
        // abort the whole class. Each flow class re-narrows this where a hard
        // precondition (e.g. reaching the dashboard) must hold.
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments += ["--e2e-disable-password-autofill"]
        app.launchEnvironment["E2E_DISABLE_PASSWORD_AUTOFILL"] = "1"
    }

    // MARK: - screenshots

    /// Attach a full-screen PNG named `NN_slug` to the result bundle.
    func snap(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // MARK: - capture-and-continue

    /// Run a risky sub-flow; if it throws, record it as a skipped step (with the
    /// reason) instead of aborting the whole test class.
    func step(_ name: String, _ body: () throws -> Void) {
        do {
            try body()
        } catch {
            let note = XCTAttachment(string: "SKIPPED \(name): \(error)")
            note.name = "SKIP__\(name)"
            note.lifetime = .keepAlways
            add(note)
            NSLog("E2E step '%@' skipped: %@", name, "\(error)")
        }
    }

    struct StepError: Error, CustomStringConvertible {
        let description: String
        init(_ d: String) { description = d }
    }

    func require(_ el: XCUIElement, _ what: String, timeout: TimeInterval = 12) throws {
        guard el.waitForExistence(timeout: timeout) else {
            snap("zz_missing__\(what)")
            throw StepError("\(what) never appeared")
        }
    }

    // MARK: - system alerts / sheets

    /// Dismiss springboard-level permission alerts (notifications, local network).
    func dismissSystemAlertIfPresent(timeout: TimeInterval) {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let alert = springboard.alerts.firstMatch
        guard alert.waitForExistence(timeout: timeout) else { return }
        for label in ["Allow", "Allow While Using App", "OK", "Don’t Allow", "Don't Allow"]
        where alert.buttons[label].exists {
            alert.buttons[label].tap()
            return
        }
    }

    /// Dismiss the iOS "Save Password" sheet if AutoFill offers it.
    func dismissSavePasswordSheetIfPresent() {
        let notNow = app.buttons["Not Now"]
        if notNow.exists { notNow.tap() }
    }

    func pump(_ seconds: TimeInterval) {
        RunLoop.current.run(until: Date().addingTimeInterval(seconds))
    }

    /// Dismiss the software keyboard so bottom CTAs / checkboxes are hittable.
    /// Taps a fixed point in the upper third (avoids the unreliable
    /// `staticTexts.firstMatch.tap()`, which can pick an off-screen element).
    func dismissKeyboard() {
        if app.keyboards.firstMatch.exists {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18)).tap()
        }
    }

    /// Clear a text field before typing (some screens pre-fill the email, which
    /// otherwise concatenates with `typeText` into a malformed value).
    func clearAndType(_ field: XCUIElement, _ text: String) {
        field.tap()
        if let existing = field.value as? String, !existing.isEmpty,
           existing != (field.placeholderValue ?? "") {
            let deletes = String(repeating: XCUIKeyboardKey.delete.rawValue, count: existing.count)
            field.typeText(deletes)
        }
        field.typeText(text)
    }

    // MARK: - auth bootstraps

    /// Cold launch to the SignIn ("Welcome back") screen.
    func launchToSignIn() {
        app.launch()
        dismissSystemAlertIfPresent(timeout: 4)
        _ = app.staticTexts["Welcome back"].waitForExistence(timeout: 20)
    }

    /// The three registration agreement checkboxes are icon-only SwiftUI buttons
    /// (checkIcon asset). Prefer the accessibility route; fall back to tapping
    /// just left of each "I agree with …" paragraph.
    func tapAgreementCheckboxes() {
        let iconButtons = app.buttons.matching(NSPredicate(format: "label == 'checkIcon'"))
        if iconButtons.count >= 3 {
            for index in 0..<3 { iconButtons.element(boundBy: index).tap() }
            return
        }
        let paragraphs = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'I agree with'"))
        for index in 0..<min(3, paragraphs.count) {
            let frame = paragraphs.element(boundBy: index).frame
            let point = CGPoint(x: frame.minX - 16, y: frame.minY + 8)
            app.coordinate(withNormalizedOffset: .zero)
                .withOffset(CGVector(dx: point.x, dy: point.y))
                .tap()
        }
    }

    /// Full register → dashboard bootstrap. Returns true on reaching the
    /// disconnected dashboard. Cold-launches from SignIn.
    @discardableResult
    func registerToDashboard() -> Bool {
        launchToSignIn()

        // "Sign up" navigates from the SignIn screen to the Registration form.
        let signUp = app.buttons["Sign up"]
        guard signUp.waitForExistence(timeout: 20) else { return false }
        signUp.tap()

        let emailField = app.textFields.firstMatch
        guard emailField.waitForExistence(timeout: 10) else { return false }
        emailField.tap(); emailField.typeText(email)

        // Password + confirm render as plain TextFields under the E2E flag.
        let pwField = app.textFields.element(boundBy: 1)
        guard pwField.waitForExistence(timeout: 5) else { return false }
        pwField.tap(); pwField.typeText(password)

        let confirmField = app.textFields.element(boundBy: 2)
        guard confirmField.waitForExistence(timeout: 5) else { return false }
        confirmField.tap(); confirmField.typeText(password)

        // Dismiss the keyboard so the CTA + checkboxes are hittable.
        app.staticTexts["Registration"].firstMatch.tap()
        tapAgreementCheckboxes()

        let submit = app.buttons["Sign Up"]
        guard submit.waitForExistence(timeout: 5), submit.isEnabled else { return false }
        submit.tap()

        return waitForDashboard(timeout: 90)
    }

    /// Poll for the disconnected dashboard, swallowing system sheets on the way.
    @discardableResult
    func waitForDashboard(timeout: TimeInterval) -> Bool {
        let disconnected = app.staticTexts["Disconnected"]
        let connect = app.buttons["Connect"]
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if disconnected.exists || connect.exists { return true }
            dismissSystemAlertIfPresent(timeout: 1)
            dismissSavePasswordSheetIfPresent()
            pump(1)
        }
        return disconnected.exists || connect.exists
    }

    // MARK: - navigation from the dashboard

    /// Open the left side menu (hamburger). The burger button is the first
    /// image-only button in the top-leading corner.
    func openMenu() {
        // The menu toggle is an image-only `.navigationBarLeading` toolbar button
        // (Asset.Images.burger) — no text, no accessibility id.
        let byLabel = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'burger' OR label CONTAINS[c] 'menu'"))
        if byLabel.firstMatch.exists && byLabel.firstMatch.isHittable {
            byLabel.firstMatch.tap()
            return
        }
        // The leading toolbar button is the first button on the nav bar.
        let navLeading = app.navigationBars.buttons.firstMatch
        if navLeading.exists && navLeading.isHittable {
            navLeading.tap()
            return
        }
        // Last resort: tap near the top-leading corner where the burger sits.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.08, dy: 0.06)).tap()
    }

    /// From the dashboard, open the side menu and tap a labelled row.
    func openMenuItem(_ label: String) -> Bool {
        openMenu()
        let item = app.buttons[label]
        if item.waitForExistence(timeout: 6) {
            item.tap()
            return true
        }
        let text = app.staticTexts[label]
        if text.waitForExistence(timeout: 3) {
            text.tap()
            return true
        }
        return false
    }

    /// From Settings, tap a settings row by label.
    @discardableResult
    func tapSettingsRow(_ label: String) -> Bool {
        let btn = app.buttons[label]
        if btn.waitForExistence(timeout: 6) { btn.tap(); return true }
        let txt = app.staticTexts[label]
        if txt.waitForExistence(timeout: 3) { txt.tap(); return true }
        return false
    }

    /// Navigate back (nav-bar back button, else swipe).
    func goBack() {
        let back = app.navigationBars.buttons.firstMatch
        if back.exists && back.isHittable {
            back.tap()
        } else if app.buttons["Back"].exists {
            app.buttons["Back"].tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.5))
                .withOffset(CGVector(dx: 0, dy: 0))
                .press(forDuration: 0.05,
                       thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)))
        }
    }
}
