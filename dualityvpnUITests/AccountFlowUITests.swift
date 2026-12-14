import XCTest

/// Flows 5, 6, 7, 9 — Subscriptions/paywall, Referral, Profile/My Account,
/// FAQ/legal/notifications.
///
/// Registers a fresh account, then walks the side menu: My account (view,
/// change email + validation, change password + mismatch, delete → confirm →
/// CANCEL), Subscriptions (plans, packages, Buy → paywall), Referral (share
/// link, Share QR, invited empty), Settings (notifications, language, legal).
final class AccountFlowUITests: E2EBase {

    func testAccountSubscriptionsReferral() throws {
        guard registerToDashboard() else {
            snap("00_bootstrap__failed")
            XCTFail("Could not reach dashboard — nothing to exercise")
            return
        }

        // NOTE ordering: the Subscriptions / Referral / Settings screens are
        // reached from the dashboard side-menu and idle cleanly, so they run
        // FIRST (reliable captures). The My Account screen's profile
        // `ProgressView` can spin forever on a fresh/unverified account, which
        // starves XCUITest's "wait for idle" and hangs element queries — so the
        // My-Account-gated sub-flows (view / change email / change password /
        // delete) run LAST and best-effort, and use short `exists` probes rather
        // than long `waitForExistence` retry loops so a spinning profile can't
        // burn the whole budget.

        // 6 — Subscriptions / paywall. Reach via Premium CTA or menu → Settings.
        step("subscriptions") {
            let premium = app.buttons["Premium"]
            if premium.waitForExistence(timeout: 4) {
                premium.tap()
            } else if openMenuItem("Settings") {
                pump(1.5)
                _ = tapSettingsRow("Subscriptions")
            }
            pump(2)
            snap("08_subscriptions__free_user")

            // Monthly / Yearly segment.
            if app.buttons["Yearly"].waitForExistence(timeout: 3) {
                app.buttons["Yearly"].tap()
                snap("09_subscriptions__yearly")
            }
            // One-time packages.
            let pkg = app.buttons.matching(NSPredicate(format: "label CONTAINS 'GB'")).firstMatch
            if pkg.waitForExistence(timeout: 3) {
                pkg.tap()
                snap("10_subscriptions__package_selected")
            }
            // Buy → StoreKit/paywall sheet (do NOT purchase). Buy may be disabled
            // if StoreKit returns no products on the sim — both states are valid.
            let buy = app.buttons["Buy"]
            if buy.waitForExistence(timeout: 3) {
                if buy.isEnabled {
                    buy.tap(); pump(3)
                    snap("11_subscriptions__buy_paywall_or_store")
                } else {
                    snap("11_subscriptions__buy_disabled_no_products")
                }
            }
        }

        // 6 — Referral (share link / Share QR / invited empty).
        step("referral") {
            returnToDashboard()
            guard openMenuItem("Refer a friend") else { throw StepError("Refer a friend not found") }
            pump(2)
            snap("12_referral__page")
            // Invited-empty state.
            if app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS[c] 'No friends invited'")).firstMatch.exists {
                snap("13_referral__invited_empty")
            }
            // Share QR bottom sheet (capture any layout bug).
            let shareQR = app.buttons["Share QR"]
            if shareQR.waitForExistence(timeout: 4) {
                shareQR.tap()
                pump(1)
                snap("14_referral__share_qr")
                // Dismiss the sheet.
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.05)).tap()
            }
            // Share link (opens the system share sheet — screenshot, don't send).
            let shareLink = app.buttons["Share link"]
            if shareLink.waitForExistence(timeout: 4) {
                shareLink.tap()
                pump(1)
                snap("15_referral__share_link_sheet")
                // Dismiss share sheet.
                if app.buttons["Close"].exists { app.buttons["Close"].tap() }
                else { app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.05)).tap() }
            }
        }

        // 9 — Settings: notifications, language, legal.
        step("settings_notifications_language_legal") {
            returnToDashboard()
            guard openMenuItem("Settings") else { throw StepError("Settings menu item not found") }
            pump(1.5)
            snap("16_settings__page")

            if tapSettingsRow("Notifications") {
                _ = app.switches.firstMatch.waitForExistence(timeout: 4)
                snap("17_notifications__settings")
                goBack()
            }
            if tapSettingsRow("Language") {
                _ = app.navigationBars["Language"].waitForExistence(timeout: 4)
                snap("18_language__list")
                goBack()
            }
            if tapSettingsRow("Privacy Policy") {
                pump(2)
                snap("19_legal__privacy_policy")
                goBack()
            }
            if tapSettingsRow("Terms of Service") {
                pump(2)
                snap("20_legal__terms_of_service")
                goBack()
            }
            // Network (exclude-VPN-traffic toggle).
            if tapSettingsRow("Network") {
                _ = app.switches.firstMatch.waitForExistence(timeout: 4)
                snap("21_network__settings")
                goBack()
            }
        }

        // 7 — My Account view + change email / password / delete. Runs LAST and
        // best-effort: the profile spinner can keep this screen from idling.
        step("my_account_view") {
            returnToDashboard()
            guard openMenuItem("My account") else { throw StepError("My account menu item not found") }
            pump(3)  // give the profile fetch a chance to resolve
            snap("22_profile__my_account")
        }

        step("change_email") {
            // Short probe (not a long retry loop) so a spinning profile can't
            // burn 90s per query.
            guard probeTapButton("Change E-mail") else {
                throw StepError("Change E-mail not reachable (profile screen not idle)")
            }
            pump(1.5)
            snap("23_change_email__form")
            let field = app.textFields.firstMatch
            if field.exists {
                field.tap(); field.typeText("bad-email")
                dismissKeyboard()
                snap("24_change_email__invalid")
            }
            goBack(); pump(1)
        }

        step("change_password") {
            guard probeTapButton("Change Password") || probeTapButton("Change password") else {
                throw StepError("Change Password not reachable (profile screen not idle)")
            }
            pump(1.5)
            snap("25_change_password__form")
            let fields = app.textFields
            if fields.count >= 3 {
                fields.element(boundBy: 0).tap(); fields.element(boundBy: 0).typeText(password)
                fields.element(boundBy: 1).tap(); fields.element(boundBy: 1).typeText("NewPass1234")
                fields.element(boundBy: 2).tap(); fields.element(boundBy: 2).typeText("Different9999")
                dismissKeyboard()
                snap("26_change_password__mismatch")
            }
            goBack(); pump(1)
        }

        step("delete_account_cancel") {
            guard probeTapButton("Delete account") else {
                throw StepError("Delete account not reachable (profile screen not idle)")
            }
            if app.alerts.firstMatch.waitForExistence(timeout: 5) {
                snap("27_delete_account__confirm_dialog")
                let cancel = app.alerts.buttons["Cancel"]
                if cancel.exists { cancel.tap() }
                snap("28_profile__after_cancel")
            }
        }
    }

    /// One-shot tap: a single `.exists` probe (not a `waitForExistence` retry
    /// loop) followed by a tap. Returns false immediately if the element isn't
    /// present in the current snapshot, so a non-idle screen can't cause the
    /// 30s×N retry hang that `waitForExistence` does.
    private func probeTapButton(_ label: String) -> Bool {
        let btn = app.buttons[label]
        guard btn.exists else { return false }
        btn.tap()
        return true
    }

    /// Pop navigation stacks and dismiss the menu until the dashboard is visible.
    private func returnToDashboard() {
        for _ in 0..<6 {
            if app.buttons["Connect"].exists || app.staticTexts["Disconnected"].exists { return }
            if app.buttons["Back"].exists { app.buttons["Back"].tap(); pump(0.5); continue }
            let navBack = app.navigationBars.buttons.firstMatch
            if navBack.exists && navBack.isHittable { navBack.tap(); pump(0.5); continue }
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
            pump(0.5)
        }
    }
}
