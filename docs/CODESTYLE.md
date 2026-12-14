# Swift — Code Style (Duality VPN)

> The conventions this repository already follows — match them.

## Architecture — three layers

- **PresentationLayer/** — `Scenes/{Feature}/{Feature}View.swift` + `{Feature}ViewModel.swift`
  (MVVM pairs), `DI/`, `Common/`, `Modifier/`, `ApplicationCoordinator/` (navigation).
- **ServiceLayer/** — `{Name}/{Name}Service.swift`, `{Name}Repository.swift`, `{Name}Protocol.swift`.
  Repositories bridge Services ↔ ViewModels. `NetworkManager/`, `ErrorHandling/`.
- **CoreLayer/** — `Extensions/{Type}+Extension.swift`, `Configurators/`, `Constants/`, `Loggers/`.
- `Models/{Domain}/{Model}.swift`.

## MVVM & state

- Views: `@MainActor struct XView: View` with `@StateObject var viewModel`. ViewModels:
  `@MainActor final class XViewModel: ObservableObject` with `@Published` properties.
- **Hybrid async/await + Combine**: service/repository methods are `async throws`; cross-layer
  reactivity via `@Published` + `AnyPublisher`/`.sink()`.
- Repositories expose a publisher, e.g. `var profilePublisher: Published<UserProfile?>.Publisher { $profile }`.

## DI

- `ServicesDI.shared` — singleton with `lazy` service/repository properties + factory methods
  (`ServicesDI.shared.dashboardViewModel()` returns a fully-wired VM).
- `PresentationDI.shared` — `@MainActor` factory methods for View creation.
- Config injected through these factories — Views/ViewModels don't reach for globals directly.

## Networking & errors

- `NetworkManager` on **Alamofire** `Session`, `async/await`; generic `executeRequest<T>()`.
- Interceptors: `EndpointFallbackInterceptor` + `AuthenticationInterceptor`; JWT refresh via
  `JWTAuthenticator`.
- Backend errors via `APIErrorCode` enum (server codes, e.g. `trafficLimitExceeded = 12003`);
  surfaced with `PresentationDI.shared.toastHandler`.

## Secrets & config

- Runtime secrets in **Keychain** (`KeychainWrapper`); non-secret prefs via `GlobalUserDefaults`.
- Backend addresses, keys and service identifiers are not in the source. They come from the
  environment file of the build (`Configs/env/*.json`, only `Configs/env/example.json` is in git), read once by
  `EnvironmentFile` in `ServicesDI` and handed to each consumer as a typed part whose `init`
  throws on a missing key (`BackendEndpoints`, `FirebaseConfig`, ...). A new value gets a key in
  the file and a field in a part, never a literal.
- Never commit decrypted config or runtime secrets.

## Naming

- Views `XView`, ViewModels `XViewModel` (`final class`), Services `XService`, Repos `XRepository`.
- **All abstractions carry the `-Protocol` suffix** (`ProfileServiceProtocol`).
- Enums PascalCase (`ConnectionStatus`, `APIErrorCode`). Extensions `Type+Extension.swift`.

## Codegen & tests

- **SwiftGen** generates `Assets.swift` + `Strings.swift` (enum `Loc`) — use generated
  accessors, never raw string keys.
- `Scripts/generate_localizations.sh` generates `Localizable.strings` and `DualityConfig.swift`
  (product ids, GB, device counts, referral reward) with the `config` submodule, the constants
  from the catalogue in `catalog/` (not in git; a stand-in otherwise) — use `DualityConfig`,
  never a literal product id or plan number.
- Tests: **Quick + Nimble** (BDD `QuickSpec`) in `Tests/dualityvpnTests/`.

## Gap to close

- No `.swiftlint.yml` / `.swiftformat` yet → add SwiftLint + SwiftFormat config so this style is
  machine-checked (tracked in the central enforcement doc).
