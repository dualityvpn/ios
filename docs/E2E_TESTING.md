# E2E testing (iOS) — XCUITest flows

The `dualityvpnUITests` target drives the Duality iOS app through deterministic
flows (cold launch → sign-in screen → email registration → dashboard, and the
flow classes below) and attaches a screenshot at each step to the result bundle.
The assertions catch functional regressions: missing buttons, a form that won't
submit, a dashboard that never appears.

## Layout

| Path | Role |
| --- | --- |
| `Tests/dualityvpnUITests/RegistrationFlowUITests.swift` | the minimal cold-launch → dashboard flow; attaches `XCTAttachment` screenshots named `NN_slug` |
| `Tests/dualityvpnUITests/E2EBase.swift` | shared launch flags, `snap()`, register→dashboard bootstrap, capture-and-continue `step(_:)` |
| `Tests/dualityvpnUITests/*FlowUITests.swift` | the flow classes listed below |

## Requirements

- **Xcode 16+**
- An **iOS 18+ simulator** runtime

## Run

```bash
xcodebuild test -project dualityvpn.xcodeproj -scheme dualityvpnUITests \
  -destination 'platform=iOS Simulator,name=<a simulator you have>'
```

Run one class with `-only-testing dualityvpnUITests/AuthFlowUITests`. The
screenshots stay in the `.xcresult` bundle; `xcrun xcresulttool export
attachments --path <bundle> --output-path <dir>` extracts them.

## Flow classes

| Class | Flows |
| --- | --- |
| `AuthFlowUITests` | welcome, register validation (empty/invalid/weak/mismatch/success), login (empty/bad-creds), forgot-password/reset, logout, Google/Apple buttons reachable |
| `DashboardFlowUITests` | dashboard disconnected, connect→connecting/permission/error (no tun), traffic/limit, premium CTA, server/location selector, routing intro/create-rule/list |
| `AccountFlowUITests` | My Account, change email + validation, change password + mismatch, delete→confirm→**CANCEL**, subscriptions (plans/packages/Buy→paywall), referral (share link / Share QR / invited empty), settings (notifications/language/legal/network) |
| `LocalizationFlowUITests` | welcome + dashboard + subscriptions in en/de/ru/ja via `-AppleLanguages (xx)`; screenshot names carry the locale |

All flow classes subclass `E2EBase`. The app exposes **no accessibility
identifiers**, so every query is by the visible English label or the field
placeholder (from `Generated/Strings.swift`). Risky sub-flows are wrapped in
`step` — one failure records a `SKIP__<name>` attachment and the rest of the
class keeps running.

## The E2E password-AutoFill opt-out

iOS attaches an "Automatic Strong Password" AutoFill cover to `SecureField`s,
and that cover swallows the synthetic keystrokes XCUITest sends — so the test
can never type a password. To avoid it, the tests pass the launch argument
`--e2e-disable-password-autofill` (and env `E2E_DISABLE_PASSWORD_AUTOFILL=1`).

`OneFieldViewModel` reads that flag (`isE2EPasswordAutofillDisabled`): when set,
password fields render as plain visible `TextField`s and their
`textContentType` is cleared. **The flag defaults to `false`, so production
builds are completely unchanged** — this is a test-only affordance, guarded at
runtime, with zero effect unless the launch arg / env var is present.

## Test data

The flows register a **real account against the backend the app was built
for**. Point the build at a development backend.

- **Email:** `<name>+e2e-<random>@<domain>`, a plus-address of the mailbox set in
  `E2E_MAILBOX` (`name@domain`); without it the addresses are on `example.com`.
- **Password:** random, generated per run.

To pin a specific account, pass `E2E_EMAIL` and `E2E_PASSWORD` as
`TEST_RUNNER_E2E_EMAIL` / `TEST_RUNNER_E2E_PASSWORD` in the environment of
`xcodebuild` (it strips the `TEST_RUNNER_` prefix); the same applies to
`E2E_MAILBOX`.
