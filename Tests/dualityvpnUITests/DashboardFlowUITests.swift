import XCTest

/// Flows 2, 3, 4 — Dashboard, Server/Location, Routing.
///
/// Registers a fresh account, then exercises the dashboard (disconnected,
/// connect attempt → connecting/permission/error with no tun, traffic/limit
/// display, free-user premium CTA), the server/location selector, and the
/// routing intro / create-rule form / rules list.
final class DashboardFlowUITests: E2EBase {

    func testDashboardServerRouting() throws {
        guard registerToDashboard() else {
            snap("00_bootstrap__failed")
            XCTFail("Could not reach dashboard — nothing to exercise")
            return
        }

        // 2a — disconnected dashboard (traffic / GB / speed / ping / premium CTA).
        snap("01_dashboard__disconnected")

        // 2d — free-user premium CTA present in the top-right.
        step("premium_cta") {
            let premium = app.buttons["Premium"]
            if premium.waitForExistence(timeout: 4) {
                snap("02_dashboard__free_user_premium_cta")
            }
        }

        // 2b — connect tap → connecting / permission / error (no tun on the sim).
        step("connect_attempt") {
            let connect = app.buttons["Connect"]
            try require(connect, "connect_button", timeout: 8)
            connect.tap()
            // A VPN-permission system alert may pop first time.
            dismissSystemAlertIfPresent(timeout: 6)
            // Capture the transient connecting / permission / error state.
            _ = app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS[c] 'Connecting' OR label CONTAINS[c] 'mailbox' OR label CONTAINS[c] 'confirm' OR label CONTAINS[c] 'error'")
            ).firstMatch.waitForExistence(timeout: 8)
            snap("03_dashboard__connect_attempt_state")
            pump(3)
            snap("04_dashboard__connect_result_state")
            // On a free/unverified account, Connect can surface a subscription
            // paywall or an email-confirm gate rather than a tunnel — dismiss it
            // so the later server/routing steps start from the dashboard.
            dismissBlockingSheet()
        }

        // Make sure we're back on the dashboard (a paywall/gate may still cover it).
        dismissBlockingSheet()

        // 3 — server / location selector.
        step("server_selection") {
            // "Change" opens the location selector from the dashboard.
            let change = app.buttons["Change"]
            try require(change, "change_server_button", timeout: 8)
            change.tap()
            try require(app.staticTexts["Select a server"], "server_list", timeout: 8)
            snap("05_servers__list")
            // Pick a different (free) server row if visible, then confirm.
            let rows = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Germany' OR label CONTAINS[c] 'United' OR label CONTAINS[c] 'France'"))
            if rows.firstMatch.waitForExistence(timeout: 4) {
                rows.firstMatch.tap()
                snap("06_servers__country_selected")
            }
            goBack()
            snap("07_dashboard__after_server_change")
            if !app.buttons["Connect"].exists && !app.staticTexts["Disconnected"].exists {
                // If we ended somewhere else, get back to the dashboard.
                goBack()
            }
        }

        // 4 — routing intro / create-rule form / rules list.
        step("routing") {
            let routing = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Routing'")).firstMatch
            if !routing.waitForExistence(timeout: 6) {
                // Fallback via menu → Settings → Routing.
                if openMenuItem("Settings") {
                    _ = app.staticTexts["Settings"].waitForExistence(timeout: 6)
                    _ = tapSettingsRow("Routing")
                }
            } else {
                routing.tap()
            }
            // Routing onboard / list (empty state features, or list).
            _ = app.staticTexts.matching(
                NSPredicate(format: "label CONTAINS[c] 'routing' OR label CONTAINS[c] 'Custom'")
            ).firstMatch.waitForExistence(timeout: 8)
            snap("08_routing__intro_or_list")

            // Create-new-rule form.
            let createNew = app.buttons["Create new"]
            if createNew.waitForExistence(timeout: 5) {
                createNew.tap()
                _ = app.staticTexts.matching(
                    NSPredicate(format: "label CONTAINS[c] 'Name' OR label CONTAINS[c] 'server' OR label CONTAINS[c] 'Direction'")
                ).firstMatch.waitForExistence(timeout: 8)
                snap("09_routing__create_rule_form")

                // Name the rule (proves the form is interactive).
                let nameField = app.textFields.firstMatch
                if nameField.waitForExistence(timeout: 4) {
                    nameField.tap(); nameField.typeText("E2E rule")
                    snap("10_routing__rule_named")
                }
                // Open the main-server dropdown to reach the server picker sheet.
                let dropdowns = app.buttons.matching(
                    NSPredicate(format: "label CONTAINS[c] 'server' OR label CONTAINS[c] 'Select'"))
                if dropdowns.firstMatch.waitForExistence(timeout: 3) {
                    dropdowns.firstMatch.tap()
                    pump(1)
                    snap("11_routing__server_picker")
                    goBack()
                }
            }
        }
    }

    /// Dismiss a paywall / email-confirm / error sheet that a free-user Connect
    /// tap can surface, returning to the dashboard. Best-effort; safe to call
    /// when nothing is covering the dashboard.
    private func dismissBlockingSheet() {
        for _ in 0..<5 {
            if app.buttons["Connect"].exists || app.staticTexts["Disconnected"].exists { return }
            if app.alerts.buttons["OK"].exists { app.alerts.buttons["OK"].tap(); pump(0.5); continue }
            // The "Unlock VPN without limits" paywall has a round "x" close in the
            // top-LEADING corner — tap that fixed spot first.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.06)).tap()
            pump(0.6)
            if app.buttons["Connect"].exists || app.staticTexts["Disconnected"].exists { return }
            // Named close / back fallbacks.
            let close = app.buttons.matching(
                NSPredicate(format: "label CONTAINS[c] 'close' OR label == 'xmark' OR label == 'x'")).firstMatch
            if close.exists && close.isHittable { close.tap(); pump(0.5); continue }
            let navBack = app.navigationBars.buttons.firstMatch
            if navBack.exists && navBack.isHittable { navBack.tap(); pump(0.5); continue }
            // Swipe the sheet down as a last resort.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15))
                .press(forDuration: 0.05,
                       thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)))
            pump(0.5)
        }
    }
}
