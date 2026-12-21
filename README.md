<div align="center">

<img src="https://dualityvpn.io/icon-192.png" width="96" height="96" alt="Duality VPN">

# Duality VPN for iOS and macOS

The iPhone, iPad and Mac client of Duality VPN: a SwiftUI app and a packet tunnel extension that
runs Xray-core.

[![Licence: GPL-3.0](https://img.shields.io/badge/licence-GPL--3.0-blue.svg)](LICENSE)
![Swift 5](https://img.shields.io/badge/swift-5-F05138.svg)
![Platform: iOS 16+, macOS 13.2+](https://img.shields.io/badge/platform-iOS%2016%2B%20%7C%20macOS%2013.2%2B-lightgrey.svg)

<a href="https://apps.apple.com/app/apple-store/id6752567973?pt=128119500&ct=github-ios&mt=8"><img src="https://tools.applemediaservices.com/api/badges/download-on-the-app-store/black/en-us?size=250x83" alt="Download on the App Store" height="56"></a>

[Website](https://dualityvpn.io/?utm_source=github&utm_medium=readme&utm_campaign=open-source&utm_content=ios) ·
[App Store](https://apps.apple.com/app/apple-store/id6752567973?pt=128119500&ct=github-ios&mt=8)

[Backend](https://github.com/dualityvpn/backend) ·
[Site](https://github.com/dualityvpn/site) ·
**iOS and macOS** ·
[Android and Windows](https://github.com/dualityvpn/flutter) ·
[Config](https://github.com/dualityvpn/config) ·
[Node](https://github.com/dualityvpn/node)

</div>

This repository is the Duality VPN app published in the App Store, one of the six repositories
linked above that the running service is built from; the app needs an account and the
[backend](https://github.com/dualityvpn/backend).

## Features

| Feature | Mechanism | Where |
|---|---|---|
| Connect, disconnect, server selection | `NETunnelProviderManager` profile driven by the app | `PresentationLayer/Scenes/Dashboard`, `Scenes/LocationSelection`, `ServiceLayer/VPNInteractor` |
| Tunnel on iOS and on macOS | `NEPacketTunnelProvider` extension running Xray-core behind Tun2SocksKit | `Sources/PacketTunnelProvider/`, `Sources/PacketTunnelProviderMac/`, `Packages/VPNService` |
| Wire protocol | Not fixed in the app. The Xray outbound comes from the backend (`POST /v4/vpn/config`, falling back to `POST /v3/vpn/config`) | `ServiceLayer/VPNConfigurationService` |
| Reconnect on a Wi-Fi to cellular change | Tunnel restart on a path change; Xray sockets bound to the active interface | `Packages/VPNService`: `NetworkChangeDecider.swift`, `XraySocketBinder.swift` |
| Routing by country | Traffic to chosen countries goes direct or through a chosen server; Xray rules over `geoip.dat` and `geosite.dat` | `Models/RoutingModel.swift`, `Scenes/RoutingList`, `Scenes/RoutingRuleSettings` |
| Kill switch | Switch "Kill switch" in Settings → Network, off by default: `includeAllNetworks` on the VPN profile, local network excluded. See [How the tunnel works](#how-the-tunnel-works) | `ServiceLayer/VPNInteractor/VPNManager.swift`, `Scenes/NetworkPrivacy` |
| IPv6 | Routed into the tunnel, see [How the tunnel works](#how-the-tunnel-works) | `Packages/VPNService`: `DualityVPNProvider.swift` |
| Sign-up, sign-in, password reset | Email and password against the backend | `ServiceLayer/Authorization/AuthorizationService.swift` |
| Sign in with Apple and with Google | Firebase Auth; the Firebase token is exchanged at the backend | `ServiceLayer/Authorization/SocialAuthService.swift` |
| Face ID or Touch ID sign-in | Credentials kept in the Keychain | `ServiceLayer/BiometricService` |
| Change of email and password | Backend requests | `Scenes/ChangeEmail`, `Scenes/ChangePassword` |
| Subscriptions and data packs, restore of purchases | StoreKit through Adapty paywalls | `Packages/SubscriptionService`, `Scenes/Subscription` |
| Traffic limit of the free plan | Shown from the limits the backend returns | `PresentationLayer/Common/Limits`, `Scenes/MyAccount` |
| Referral | Invite link, QR code, applying a code, claiming rewards | `Scenes/Referral`, `ServiceLayer/ReferralService` |
| Router setup | A side menu row "Set up a router" with the "New" badge opens a screen that says what a VPN on the router does and links to the guide on the site (`website_url` + `/router`): opened in the in-app browser, or sent with the share sheet | `Scenes/RouterSetup`, `Scenes/MenuView/MenuView.swift`, `CoreLayer/Constants/RouterSetupGuide.swift` |
| 21 interface languages | Switchable inside the app | `CoreLayer/Managers/LanguageManager.swift`, `Resources/Strings` |
| Shortcuts actions | App Intents that turn the VPN on and off | `Models/AppIntent`, `ServiceLayer/AppShortcutProvider` |
| Push notifications | APNs registration | `ServiceLayer/NotificationManager/APNsManager.swift` |
| Update check | Against the version the backend requires | `CoreLayer/Configurators/VersionCheckerConfigurator.swift` |
| App Store review prompt | StoreKit | `ServiceLayer/ReviewPrompt` |

Paths in the last column are relative to `Sources/App/` unless they start with `Packages/` or
`Sources/`. `Scenes/` is `PresentationLayer/Scenes/`.

The languages are Arabic, Armenian, English, French, German, Greek, Hindi, Indonesian, Italian,
Japanese, Kazakh, Kyrgyz, Polish, Portuguese, Romanian, Russian, Spanish, Turkish, Ukrainian,
Uzbek and Vietnamese.

## How the tunnel works

```
 apps ──▶ utun ──▶ Tun2SocksKit ──▶ Xray (SOCKS on 127.0.0.1:10800) ──▶ VPN server
```

- The app asks the backend for a connection configuration (`POST /v4/vpn/config`) and hands it to
  the extension. The outbound protocol and the server address are whatever that configuration
  says.
- When the `/v4` configuration does not connect (its request fails in transport or gets an HTTP
  error without the backend's error body, or the tunnel does not pass the touch check or connect
  in time), the app requests the previous configuration (`POST /v3/vpn/config`, same request and
  response without the uTLS fingerprint) once and connects with it. Authentication errors, errors
  the backend reports, no internet and a cancel do not fall back. After such a fallback the
  following connects of the same app process go straight to `/v3`; the next launch tries `/v4`
  again. The choice is made in `VPNConnectionRepository` and `VPNConfigurationVersionPolicy`.
  The Shortcuts action reconnects with the configuration of the last connect.
- The extension runs [Xray-core](https://github.com/XTLS/Xray-core) from the prebuilt `LibXray`
  framework and [Tun2SocksKit](https://github.com/EbrahimTahernejad/Tun2SocksKit), which turns
  packets from the tunnel interface into SOCKS connections to Xray.
- The tunnel takes the IPv4 and the IPv6 default route with an MTU of 8500
  (`DualityVPNProvider.swift`, `createTunnelSettings`). The tunnel interface has the IPv6 address
  `fd00:10:10::2/64`, a unique local address (`ISPTunnelConfig.swift`), so IPv6 does not leave
  next to the tunnel. The servers have no IPv6. For HTTP and TLS, Xray's sniffing (below) replaces
  the IPv6 address with the host name, which the server reaches over IPv4; other IPv6 connections
  fail at the server. With a unique local address on the tunnel, address selection (RFC 6724)
  prefers IPv4 for a name that has both kinds of address.
- Kill switch: the switch "Kill switch" in Settings → Network (`Scenes/NetworkPrivacy`), stored
  in the app group (`GlobalUserDefaults.killSwitchEnabled`, default off). `VPNManager` writes it to
  the VPN profile as `includeAllNetworks` with `excludeLocalNetworks = true`, every time the profile
  is saved, and reconnects a running tunnel when the switch changes. `excludeAPNs` and
  `excludeCellularServices` keep the system default (`true`). With the switch on, the system routes
  all traffic into the tunnel except the services Apple always exempts (DHCP, captive portal
  sign-in, VoLTE, a paired Apple Watch), so traffic does not go out next to the tunnel while it is
  down. It is off by default because `includeAllNetworks` can cut the connection on some systems.
- With the kill switch on, the extension reaches its servers by IP address, not by host name. The
  system drops the DNS queries made for the extension's own connections (mDNSResponder is not
  exempt from `includeAllNetworks`), so a name works only while it is in the system's DNS cache.
  The backend sends each server's IPv4 address as `ip_address` next to the host name, on every
  outbound the app dials itself (the bridge, not the exit server behind it). On every start and
  restart of the stack, when the running tunnel has `includeAllNetworks`, `ServerAddressRewriter`
  puts that address in `address`; the TLS `serverName` and the WebSocket host stay the host name.
  The address first goes through `getaddrinfo`, so on an IPv6-only network
  with NAT64 the system replaces it with the synthesized IPv6 address. For a literal,
  `getaddrinfo` does not ask mDNSResponder (seen on an IPv4 network: libinfo calls its NAT64
  synthesis in the process and returns). Without the kill switch, or with a configuration that has no `ip_address` (an older
  backend, a saved configuration), the host name is dialled as before. Xray runs from
  `xray_config.json` next to the configuration the app wrote, which stays as the backend sent it
  (`Packages/VPNService`: `ServerAddressRewriter.swift`, `ConfigurationLoader.swift`).
- With the kill switch on, Xray also resolves names itself, never with the system resolver. The
  backend routes some connections to `direct_out`, outside the VPN server: its own API hosts
  (`VPN_DIRECT_DOMAINS`) and the countries the user sends direct (Bypass). Xray then needs the
  address of the sniffed host name, and with `domainStrategy: IPOnDemand` it also resolves a name
  to check a `geoip:` rule. `BuiltInDNSRewriter` adds a `dns` section to `xray_config.json`:
  DNS over HTTPS to `https+local://1.1.1.1/dns-query` and then `https+local://8.8.8.8/dns-query`,
  IPv4 answers only (`queryStrategy: UseIPv4`), 2 s per server. The servers are IP literals, so
  reaching them needs no lookup, and both certificates name the IP address. `+local` makes Xray
  dial them from the extension on the physical interface, not through the routing rules. Each
  `freedom` outbound gets `domainStrategy: ForceIPv4`: it dials the address from that DNS and, if
  the lookup fails, fails the connection instead of asking the system. A failed lookup for a
  `geoip:` rule leaves the rule unmatched and the next rule decides (by default, the VPN server).
  These queries exist only with the kill switch on, only for names routed direct or checked
  against an IP rule (with Bypass, every host name that no earlier rule matched), and go from the
  user's own address to Cloudflare or Google, in place of the queries the system would otherwise
  send to the network's resolver. Without the kill switch the
  configuration is not touched and Xray resolves with the system as before
  (`Packages/VPNService`: `BuiltInDNSRewriter.swift`, `ConfigurationLoader.swift`).
- The DNS servers of the tunnel, for the apps on the device, are `8.8.4.4` and `1.1.1.1`, set for
  all domains; those queries follow Xray's routing rules like other traffic
  (`Packages/VPNService/Sources/VPNService/Models/ISPTunnelConfig.swift`).
- One code base serves both platforms. On iOS it is a regular app (`Sources/App/DualityApp.swift`),
  on macOS a menu bar app (`Sources/App/DualityAppMacOSX.swift`). Each starts its own packet tunnel
  extension.

What the tunnel does not do:

| | Fact | Where |
|---|---|---|
| IPv6 to the internet | The servers have no IPv6. IPv6 goes into the tunnel, and what the server cannot reach by IPv4 fails there. | `DualityVPNProvider.swift`, `createTunnelSettings` |
| Kill switch on an IPv6-only network | Not tested. With the kill switch on, the server is dialled by its IPv4 address. On a NAT64 network the address is first passed through `getaddrinfo`, which synthesizes the IPv6 address from the NAT64 prefix the system has learned for the network; whether that prefix is there when the tunnel already owns the default route has not been tried on such a network. Without a prefix and without the system's CLAT, the connection fails. Xray's own DNS (`1.1.1.1`, `8.8.8.8`) and the direct connections it resolves are IPv4 only, so on such a network without CLAT the hosts routed direct (the backend's API hosts, Bypass) fail. | `ServerAddressRewriter.swift`, `BuiltInDNSRewriter.swift` |
| Kill switch by default | Off until the user turns it on. With it off, traffic uses the normal connection while the tunnel is down. There are no on-demand rules. | `ServiceLayer/VPNInteractor/VPNManager.swift` |
| Sniffing | The local SOCKS inbound has Xray sniffing enabled for HTTP and TLS, so Xray reads the host name of a connection to route it. | `Packages/VPNService/Sources/VPNService/InboundsConfig.swift` |

## Architecture

Three layers inside `Sources/App/`, described in [docs/CODESTYLE.md](docs/CODESTYLE.md):

| Layer | Holds |
|---|---|
| `PresentationLayer/` | SwiftUI views and view models in MVVM pairs under `Scenes/`, the coordinator, shared components |
| `ServiceLayer/` | Services and repositories. Repositories sit between services and view models. Networking is `NetworkManager` on Alamofire with `async`/`await` |
| `CoreLayer/` | Extensions, configurators, constants, loggers |

Rules the code follows:

- Views are `@MainActor` structs with a `@StateObject` view model; view models are
  `@MainActor final class ... ObservableObject`.
- Service and repository methods are `async throws`; state crosses layers through `@Published`
  properties and Combine publishers.
- Dependencies are wired in `PresentationLayer/DI/ServicesDI.swift` (`ServicesDI`,
  `PresentationDI`). Views and view models get configuration from these factories.
- Protocols carry the `Protocol` suffix.
- Strings and assets are used through the SwiftGen accessors, product identifiers and plan
  numbers through `DualityConfig`.

```
.
├── Sources/
│   ├── App/                    the app
│   ├── PacketTunnelProvider/   tunnel extension, iOS
│   ├── PacketTunnelProviderMac/  tunnel extension, macOS
│   └── PacketTunnelCommon/     code shared by both extensions
├── Packages/
│   ├── CoreLayer/              build configuration, messages between app and extension
│   ├── Logger/                 logging
│   ├── NetworkLayer/           connectivity state, ping
│   ├── SubscriptionService/    purchases and paywalls, generated plan constants
│   ├── UserDefaults/           typed UserDefaults wrapper
│   └── VPNService/             the tunnel: Xray, Tun2SocksKit, network change handling
├── Tests/
│   ├── dualityvpnTests/        unit tests (Quick, Nimble)
│   └── dualityvpnUITests/      XCUITest flows
├── Configs/
│   ├── Identity.xcconfig       build settings of the identity: bundle ids, App Group, team, domains
│   └── env/                    example of the environment file
├── Scripts/                    strings and plan constants, environment file; SwiftGen 6.6.2
│                               binary used by the build, with its licence (swiftgen/)
├── deps/
│   ├── fetch.sh                puts in place what a build downloads
│   ├── downloads.lock          what a build downloads: geo databases, tag of the artwork
│   └── placeholders/           stand-ins for the artwork that is not in the repository
├── config/                     git submodule: strings, product identifiers, plan parameters
├── ci_scripts/                 Xcode Cloud script: environment files, then deps/fetch.sh
└── dualityvpn.xcodeproj
```

## Build

### Requirements

Values from `dualityvpn.xcodeproj` and the package manifests.

| | Value |
|---|---|
| App, iOS | iOS 16.0 |
| App, macOS | macOS 13.2 |
| Tunnel extension, iOS | iOS 16.0 |
| Tunnel extension, macOS | macOS 14.0 |
| Swift language version | 5 (`SWIFT_VERSION = 5.0`) |
| Swift tools version of the local packages | 5.9 |
| Project format | Xcode 14.0 compatible (`objectVersion = 56`) |
| Dependencies | Swift Package Manager, resolved by Xcode |

The build below was checked with Xcode 26.0.1.

### Commands

```
git clone https://github.com/dualityvpn/ios.git
cd ios
make setup
make build
```

`make help` lists the targets. Each one is a thin call of a script or of `xcodebuild`:

| Target | Runs |
|---|---|
| `make setup` | `make fetch`, then `git submodule update --init` (a submodule that cannot be checked out is a warning), then `Scripts/generate_localizations.sh` |
| `make fetch` | `deps/fetch.sh`: puts in place what `deps/downloads.lock` lists, see [What a build downloads](#what-a-build-downloads) |
| `make build` | `xcodebuild -project dualityvpn.xcodeproj -scheme dualityvpn -sdk iphonesimulator -configuration Debug CODE_SIGNING_ALLOWED=NO build` |
| `make build-mac` | the same with `-destination 'platform=macOS'` in place of `-sdk iphonesimulator` |
| `make test SIMULATOR='<name>'` | the unit tests, see [Tests](#tests) |
| `make localizations` | `Scripts/generate_localizations.sh`, see [Strings and product constants](#strings-and-product-constants) |
| `make clean` | `xcodebuild -project dualityvpn.xcodeproj -scheme dualityvpn clean` |

`make setup` does not write an environment file: without one the build uses `Configs/env/example.json`.

The scheme `dualityvpn` builds the target `Duality VPN` and both tunnel extensions. Xcode
downloads the Swift packages on the first build, including the `LibXray` binary framework named
in `Packages/VPNService/Package.swift`.

The simulator build is a compile check: packet tunnel extensions do not run in the iOS
Simulator. To use the VPN, build for a device with your own signing.

| Target | Scheme | Environment file |
|---|---|---|
| `Duality VPN` | `dualityvpn` | `Configs/env/prod.json` |
| `Duality VPN dev` | `dualityvpn dev` | `Configs/env/dev.json` |
| `Duality VPN dmg` | `Duality VPN DMG` | `Configs/env/prod.json` |

### What is not in the repository

| Input | Supplied by | Without it |
|---|---|---|
| Environment file (`Configs/env/prod.json`, `Configs/env/dev.json`) | You: copy `Configs/env/example.json` and fill it in. See [Configuration](#configuration) | The build uses `Configs/env/example.json` with a warning and the app has no working backend. An archive stops |
| Illustrations and app icon | `deps/fetch.sh`, run by the build phase "Put assets in place" | The stand-ins from `deps/placeholders/` are copied in, with a warning. An archive stops |
| `geoip.dat`, `geosite.dat` | `deps/fetch.sh`, run once after cloning by `make setup` | Xcode stops at the missing resource |
| `LibXray.xcframework` | Swift Package Manager, from the URL and checksum in `Packages/VPNService/Package.swift` | Package resolution fails |
| Identity: bundle identifiers, App Group, development team, universal-link domains (`Configs/Identity.private.xcconfig`) | `deps/fetch.sh`, from the private assets repository; or you, with your own values. See [Configuration](#configuration) | The example values of `Configs/Identity.xcconfig`: simulator builds work with `CODE_SIGNING_ALLOWED=NO`, device builds need your own team and ids. An archive or a Release build stops |
| Product catalogue (`catalog/`: products, store ids, trials, paywall placements) | `deps/fetch.sh`, from the private assets repository | No `catalog/`; the product constants are the stand-in. An archive stops |
| Product constants (`DualityConfig.swift`) | `Scripts/generate_localizations.sh`, from `catalog/`, run by `make setup`, the build phase "SwiftGen" and Xcode Cloud. See [Strings and product constants](#strings-and-product-constants) | The stand-in from `deps/placeholders/`, the constants of the example catalogue of the config repository, put in place by `deps/fetch.sh`. An archive stops |
| `config` submodule | `git submodule update --init`, which `make setup` runs | The committed strings are used and the constants in place are kept (the stand-in when there are none). An archive stops |

### Build phases

Every build of an app target runs these script phases, in this order:

| Phase | Script | Effect |
|---|---|---|
| "Put assets in place" | `FETCH_ONLY=assets deps/fetch.sh`: only the `[private assets]` block of `deps/downloads.lock` | Copies the artwork or the stand-ins into the asset catalogs before they are compiled. It downloads no public file. An archive or a Release build stops while the example identity of `Configs/Identity.xcconfig` is in effect |
| "SwiftGen" | `Scripts/generate_localizations.sh` (`--require-real` for an archive), then `Scripts/swiftgen/bin/swiftgen` | Regenerates the strings and the product constants with `config/`, then writes `Sources/App/Generated/Assets.swift` and `Sources/App/Generated/Strings.swift` |
| "Bundle environment file" | `Scripts/bundle_env.sh` | Copies the environment file into the app as `AppEnvironment.json` and writes two URL schemes into the built `Info.plist` |

The project also has a phase "Upload dSYMs to Crashlytics", which reads `firebase_app_id` from the
bundled `AppEnvironment.json`.

These phases write to tracked files (the strings and the stand-in constants), so a build can
leave the working tree modified when the config submodule has moved.

### What a build downloads

`deps/fetch.sh` is a copy of `fetch/fetch.sh` in [dualityvpn/config](https://github.com/dualityvpn/config#fetchsh), the same in every repository that has it: edit it there and copy it here. The workflow `fetch.sh` fails when the two differ.

`deps/downloads.lock` is the list of what a build takes from outside the repository, one block per
entry. `deps/fetch.sh` puts each entry in place; `make fetch` and `make setup` run it, and so
does Xcode Cloud. With every file in place it uses no network.

| Entry | Destination | Source | Licence |
|---|---|---|---|
| `geoip.dat` | `Sources/App/Resources/GeoData/` | [v2fly/geoip](https://github.com/v2fly/geoip), release `202602050222` | CC BY-SA 4.0 |
| `geosite.dat` | `Sources/App/Resources/GeoData/` | [v2fly/domain-list-community](https://github.com/v2fly/domain-list-community), release `20260210190702`, published there as `dlc.dat` | MIT |
| Illustrations and app icon | the asset catalogs, see below | the private assets repository, at the tag in `deps/downloads.lock` | licensed from a third party, not redistributable |

Xray reads `geoip.dat` and `geosite.dat` for routing rules by country and by domain list. Each
public file has a block that pins a `url` and a `sha256` and names its destination in `to`. The
script downloads a file only when the one in place is missing or differs, and refuses a download
whose checksum differs.

The illustrations are licensed from a third party under a licence that does not allow
redistribution, so they are not in this repository. The eight files are:

| Directory | Files |
|---|---|
| `Sources/App/Resources/Images.xcassets/Background/` | the PDF of `authorization_background`, `menu_background`, `referral_background`, `routing_onboard_background` |
| `Sources/App/Resources/Images.xcassets/Dashboard/` | the PDF of `figure_connected`, `figure_disconnected` |
| `Sources/App/Resources/Images.xcassets/launch.imageset/` | `launch.png` |
| `Sources/App/Resources/AppIcon.icon/Assets/` | `1024.png` |

A clone builds and runs with neutral stand-ins of the same size, kept in `deps/placeholders/`.
`deps/fetch.sh` copies the real files into the paths above when it finds the private assets
repository, and the stand-ins otherwise. It looks in this order:

1. `DUALITY_ASSETS_DIR`: a checkout of the assets repository;
2. `../assets` or `../duality-assets`: a checkout next to this repository;
3. `ASSETS_REPO_URL`: the repository is cloned into `.assets-cache/` at the tag in
   `deps/downloads.lock`, as Xcode Cloud does from `ci_scripts/ci_post_clone.sh`.

`deps/fetch.sh --require-real` fails without the real files; the build phase and Xcode Cloud
pass it for an archive.

The private assets also put the operator's identity in `Configs/Identity.private.xcconfig` (not in
git; no stand-in, the example values of `Configs/Identity.xcconfig` apply without it). Build
settings are read when a build starts, so run `make fetch` before the first build of a clone.

The private assets also put the product catalogue in `catalog/` (`products.json`, `plans.json`,
`paywalls.json`; not in git). It has no stand-in: without access there is no `catalog/`, and the
product constants generated from it are replaced by their stand-in, see
[Strings and product constants](#strings-and-product-constants).

`LibXray.xcframework` is not in `deps/downloads.lock`: Swift Package Manager downloads it, see
[The tunnel library](#the-tunnel-library).

### Strings and product constants

Interface strings, plan numbers and product facts have one source, the
[config](https://github.com/dualityvpn/config) repository, which is the `config` git submodule
(`.gitmodules`). Its generator (`python3 -m duality_config.tools.generate --platforms ios`, Python
3.10 or later) writes:

| File | From | In git |
|---|---|---|
| `Sources/App/Resources/Strings/<locale>.lproj/Localizable.strings`, for the locales already in the repository (all 21 of the config) | the strings of the config | yes |
| `Packages/SubscriptionService/Sources/SubscriptionService/Generated/DualityConfig.swift`: product identifiers, data pack sizes, App Store trials, device counts per plan, referral rewards, paywall placements and tags | the product catalogue in `catalog/` | no |
| `deps/placeholders/Packages/SubscriptionService/Sources/SubscriptionService/Generated/DualityConfig.swift`, the stand-in of that file | the example catalogue of the config (`examples/minimal`) | yes |

The product catalogue is the operator's and is not in this repository: `deps/fetch.sh` copies
it into `catalog/` from the private assets repository (see
[What a build downloads](#what-a-build-downloads)). The app does not read it; it uses
`DualityConfig`.

`Scripts/generate_localizations.sh` writes all three. `make setup`, the build phase "SwiftGen" and
Xcode Cloud run it.

- Without access to the private assets there is no `catalog/`: `deps/fetch.sh` copies the
  stand-in `DualityConfig.swift` from `deps/placeholders/` with the artwork, and the app builds and runs
  with the example catalogue's identifiers and numbers (`example.premium.month`, placement
  `example_onboarding`). Purchases do not work with them. A `catalog/` left from an earlier fetch
  is used until it is deleted.
- Without the submodule or without Python 3.10+ the script prints a warning and changes nothing,
  except that it puts the stand-in where there is no `DualityConfig.swift`. It looks for Python as
  `PYTHON`, `python3`, `python3.1x` and in Homebrew's locations, because the `python3` an Xcode
  build phase finds first can be the system's 3.9.
- An archive passes `--require-real`: the script then fails without `catalog/`, the submodule or
  Python 3.10+, and when it had to change `DualityConfig.swift`. That file belongs to a package
  that is compiled before the build phase runs, so a change takes effect on the next build: run
  `make setup` (or the script) before an archive. Xcode Cloud runs it after the clone.

`DUALITY_CONFIG_DIR` names another checkout of the config repository to generate from, and
`PYTHON` another interpreter. Do not edit `Localizable.strings` or `DualityConfig.swift` by hand;
after moving the submodule to a new version, commit the strings and the stand-in.

Prices are not in this repository. The app shows the prices StoreKit returns for the products of
an Adapty paywall
(`Packages/SubscriptionService/Sources/SubscriptionService/SubscriptionService.swift`), and the
trial line from the store's offer, not from `DualityConfig`.

### The tunnel library

`LibXray` is a prebuilt `xcframework` of [libXray](https://github.com/XTLS/libXray), the gomobile
wrapper of Xray-core, built from a fork that adds a dialer controller for Apple platforms.
`XraySocketBinder` uses it to bind each Xray socket to a network interface (`IP_BOUND_IF`). The
patch and the build steps are in
[docs/PHASE2_LIBXRAY_SOCKET_BINDING.md](docs/PHASE2_LIBXRAY_SOCKET_BINDING.md). The binary is a
release asset of [dualityvpn/artifacts](https://github.com/dualityvpn/artifacts) (release
`libxray-apple-1.7`); the download URL and the checksum are in `Packages/VPNService/Package.swift`.

### Xcode Cloud

`ci_scripts/ci_post_clone.sh` runs after the clone, before anything is compiled, and does three
things:

| Step | Input | Behaviour |
|---|---|---|
| Writes `Configs/env/prod.json` and `Configs/env/dev.json` | Secret environment variables `ENV_PROD_JSON`, `ENV_DEV_JSON`. Each holds a whole file, as JSON on one line or as base64 of the file | A workflow that archives stops when `ENV_PROD_JSON` is not set. Other actions continue with `Configs/env/example.json` |
| Runs `deps/fetch.sh` | `deps/downloads.lock`; secret environment variable `ASSETS_REPO_URL` | An archive runs it with `--require-real` and stops without the real files. Other actions continue with the stand-ins. Stops on a checksum mismatch |
| Runs `Scripts/generate_localizations.sh` | the `config` submodule (checked out by Xcode Cloud when it has access to the config repository, else here with the secret environment variable `DUALITY_CONFIG_TOKEN`, a read-only token); Python 3.10+ (installed with Homebrew when the image has none and `catalog/` is there) | An archive runs it with `--require-real` and stops when it cannot generate the constants from `catalog/`. Other actions continue with the stand-in constants |

## Tests

| Suite | Where | Runs with |
|---|---|---|
| Unit tests (Quick, Nimble) | `Tests/dualityvpnTests/` | scheme `dualityvpnTests` |
| Tunnel package tests | `Packages/VPNService/Tests` | the `VPNServiceTests` target of the package |
| UI flows (XCUITest) | `Tests/dualityvpnUITests/` | scheme `dualityvpnUITests` |

```
make test SIMULATOR='<a simulator you have>'
```

It runs:

```
xcodebuild test -project dualityvpn.xcodeproj -scheme dualityvpnTests \
  -destination 'platform=iOS Simulator,name=<a simulator you have>'
```

The flows in `Tests/dualityvpnUITests/` register accounts on the backend the app points to. Read
[docs/E2E_TESTING.md](docs/E2E_TESTING.md) before running them. A network change cannot be tested
in the Simulator; the on-device procedure is in
[docs/NETWORK_SWITCH_TESTING.md](docs/NETWORK_SWITCH_TESTING.md).

## Configuration

The repository holds no backend address, key or service identifier of the published app in its
source. A build takes them from an environment file; the project settings below stay in the
project.

| What | Where |
|---|---|
| Development team, bundle identifiers, App Group, universal-link domains | `Configs/Identity.xcconfig`, the base configuration of the project: example values, overridden by `Configs/Identity.private.xcconfig` (not in git; from the private assets, or written by you). Every target's bundle id is derived from `APP_BUNDLE_ID`; the entitlements take `APP_GROUP_ID` and the domains; the app and the extensions read the bundle id and the App Group from their `Info.plist` (`DualityAppBundleID`, `DualityAppGroup`) |
| Capabilities: Network Extension (packet tunnel), Sign in with Apple, Associated Domains, Push Notifications, Keychain group | `Sources/App/DualityVPN.entitlements` |
| Backend, keys, Firebase, Adapty, AppsFlyer, links | the environment file, see below |
| In-app products | App Store Connect products with the identifiers in `DualityConfig.Product` |

### Environment file

One JSON file per environment: a flat object whose values are strings.

| File | In git | Used by |
|---|---|---|
| `Configs/env/example.json` | yes | any build whose own file does not exist |
| `Configs/env/prod.json` | no | targets `Duality VPN`, `Duality VPN dmg` |
| `Configs/env/dev.json` | no | target `Duality VPN dev` |

To build against your own backend, copy `Configs/env/example.json` to `Configs/env/prod.json` and
fill it in.

- The file of a target is the build setting `APP_ENV_FILE`. To build a target with another file,
  pass the setting: `xcodebuild ... APP_ENV_FILE=Configs/env/dev.json`.
- The build phase "Bundle environment file" (`Scripts/bundle_env.sh`) copies the file into the app
  as `AppEnvironment.json`. When the file does not exist it copies `Configs/env/example.json` and prints a
  warning; an archive stops instead. A file that is not valid JSON stops the build.
- The same script writes the URL schemes of Google sign-in (`firebase_reversed_client_id`) and of
  Firebase Auth (derived from `firebase_app_id`) into the built `Info.plist`.
- `EnvironmentFile` (`Sources/App/CoreLayer/Constants/EnvironmentFile.swift`) reads the file once,
  in `ServicesDI`. Each consumer gets a typed part: `BackendEndpoints`, `ConfigDecryptionSecrets`,
  `AdaptyConfig`, `AppsFlyerConfig`, `FirebaseConfig`, `LegalLinks`, `AppStoreLink`.
- Firebase is configured in code from the file (`FirebaseConfigurator`); there is no
  `GoogleService-Info.plist`.
- The file is inside every built app, readable by anyone who has the app.

| Key | Meaning |
|---|---|
| `env` | `prod` or `dev` |
| `website_url` | public website |
| `terms_and_conditions_url` | terms of service page |
| `privacy_policy_url` | privacy policy page |
| `bandwidth_policy_url` | bandwidth policy page |
| `vpn_privacy_policy_url` | VPN privacy policy page |
| `app_store_url` | App Store page the update prompt opens |
| `api_touch_endpoint` | base URL of the connection touch request |
| `api_endpoints` | base URLs of the API, comma-separated, in the order they are tried |
| `connectivity_config_url` | URL of the encrypted file with newer API addresses |
| `encryption_password` | password the key of that file is derived from |
| `encryption_salt` | PBKDF2 salt of that file, base64 |
| `encryption_iv` | AES initialisation vector of that file, 16 bytes, base64 |
| `adapty_api_key` | Adapty public SDK key |
| `adapty_placements_ids` | Adapty placement ids whose products are loaded, separated by commas or spaces |
| `appsflyer_dev_key` | AppsFlyer dev key |
| `appsflyer_app_id` | App Store id given to AppsFlyer, with the `id` prefix |
| `appsflyer_one_link_id` | AppsFlyer OneLink template id of the invite links |
| `appsflyer_one_link_domain` | branded domain of the invite links |
| `firebase_app_id` | Firebase `GOOGLE_APP_ID` |
| `firebase_messaging_sender_id` | Firebase `GCM_SENDER_ID` |
| `firebase_api_key` | Firebase `API_KEY` |
| `firebase_project_id` | Firebase `PROJECT_ID` |
| `firebase_storage_bucket` | Firebase `STORAGE_BUCKET` |
| `firebase_client_id` | Google OAuth client id, `CLIENT_ID` |
| `firebase_reversed_client_id` | `REVERSED_CLIENT_ID`, the URL scheme of Google sign-in |

The iOS app does not read `website_url` and `vpn_privacy_policy_url`. The domain of the invite
links is also in `Sources/App/DualityVPN.entitlements` (`applinks:`), which the file does not
change.

A missing or malformed key does not stop the app at launch. The part that needs it reports a
non-fatal error and its feature does not work: requests go to an address that does not resolve,
Firebase stays unconfigured (no crash reports, no sign-in with Apple or Google), Adapty and
AppsFlyer are not started. The three legal links fall back to the pages of the public website.

## Built on

Versions are the ones pinned in `Package.resolved` of the project.

| Component | What it does here | Version | Upstream | Licence |
|---|---|---|---|---|
| Xray-core | Proxy core inside the tunnel extension: outbound to the server, routing rules | in `LibXray` | [XTLS/Xray-core](https://github.com/XTLS/Xray-core) | MPL-2.0 |
| libXray | gomobile wrapper that makes Xray-core an `xcframework`; used from a fork, see [The tunnel library](#the-tunnel-library) | fork release v1.7 | [XTLS/libXray](https://github.com/XTLS/libXray) | MIT |
| Tun2SocksKit | Turns packets of the tunnel interface into SOCKS connections | 4.13.0 | [EbrahimTahernejad/Tun2SocksKit](https://github.com/EbrahimTahernejad/Tun2SocksKit) | MIT |
| hev-socks5-tunnel | The tun2socks engine inside Tun2SocksKit, as the `HevSocks5Tunnel` binary | in Tun2SocksKit | [heiher/hev-socks5-tunnel](https://github.com/heiher/hev-socks5-tunnel) | MIT |
| geoip | `geoip.dat`, country ranges for routing rules | `202602050222` | [v2fly/geoip](https://github.com/v2fly/geoip) | CC BY-SA 4.0 |
| domain-list-community | `geosite.dat`, domain lists for routing rules | `20260210190702` | [v2fly/domain-list-community](https://github.com/v2fly/domain-list-community) | MIT |
| Alamofire | HTTP client under `NetworkManager` | 5.9.1 | [Alamofire/Alamofire](https://github.com/Alamofire/Alamofire) | MIT |
| Firebase Apple SDK | `FirebaseAuth` for Apple and Google sign-in, `FirebaseCrashlytics` for crash reports | 12.8.0 | [firebase/firebase-ios-sdk](https://github.com/firebase/firebase-ios-sdk) | Apache-2.0 |
| Google Sign-In | Google sign-in flow | 9.0.0 | [google/GoogleSignIn-iOS](https://github.com/google/GoogleSignIn-iOS) | Apache-2.0 |
| Adapty SDK | `Adapty`, `AdaptyUI`: purchases and paywalls | 3.15.7 | [adaptyteam/AdaptySDK-iOS](https://github.com/adaptyteam/AdaptySDK-iOS) | MIT |
| AppsFlyer SDK | `AppsFlyerLib`: install attribution, invite links. Binary framework | 6.17.0 | [AppsFlyerSDK/AppsFlyerFramework-Static](https://github.com/AppsFlyerSDK/AppsFlyerFramework-Static) | see upstream |
| KeychainSwift | Keychain access | 20.0.0 | [evgenyneu/keychain-swift](https://github.com/evgenyneu/keychain-swift) | MIT |
| Lottie | Animations | 4.5.0 | [airbnb/lottie-ios](https://github.com/airbnb/lottie-ios) | Apache-2.0 |
| SwipeActions | Swipe actions in lists | 1.1.0 | [aheze/SwipeActions](https://github.com/aheze/SwipeActions) | MIT |
| MenuBarExtraAccess | Control of the menu bar window on macOS | 1.2.2 | [orchetect/MenuBarExtraAccess](https://github.com/orchetect/MenuBarExtraAccess) | MIT |
| Pulse | `Pulse`, `PulseUI`: on-device log of the app's network requests for the debug menu | 4.0.1 | [kean/Pulse](https://github.com/kean/Pulse) | MIT |
| swift-log | Logging API in `Packages/Logger` | 1.4.2 | [apple/swift-log](https://github.com/apple/swift-log) | Apache-2.0 |
| SwiftyPing | ICMP ping in `Packages/NetworkLayer` | branch `master` | [samiyr/SwiftyPing](https://github.com/samiyr/SwiftyPing) | MIT |
| SwiftGen | Build-time generation of `Assets.swift` and `Strings.swift`; binary and licence in `Scripts/swiftgen/` | 6.6.2 | [SwiftGen/SwiftGen](https://github.com/SwiftGen/SwiftGen) | MIT |
| Quick | Test framework, tests only | 7.6.2 | [Quick/Quick](https://github.com/Quick/Quick) | Apache-2.0 |
| Nimble | Test matchers, tests only | 13.5.0 | [Quick/Nimble](https://github.com/Quick/Nimble) | Apache-2.0 |

Transitive packages (Google utilities, gRPC, abseil, AppAuth and others) are listed in
`dualityvpn.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`.

## Privacy and security facts

Third-party services the app talks to:

| Service | SDK | What it is used for and what it receives |
|---|---|---|
| Backend | none (Alamofire) | Account, server list, connection configuration, limits, referral. Sign-up and the profile send the push notification token of the device (`RegistrationViewModel.swift`, `ProfileService.swift`). Sign in with Apple or Google sends a device fingerprint built from the vendor identifier (hardware UUID on macOS), OS version and device model (`SocialAuthService.swift`). The country and public IPv4 address of the device, for the network setting and the dashboard, come from the backend's touch request (`client/connection/touch`, signed in only); no other service is asked. |
| Firebase Auth | `FirebaseAuth` | Sign in with Apple and with Google. The Firebase token is exchanged at the backend (`auth/login/firebase`). |
| Google Sign-In | `GoogleSignIn` | The Google sign-in flow. |
| Firebase Crashlytics | `FirebaseCrashlytics` | Crash reports and non-fatal error reports (`CoreLayer/Loggers/CrashlyticsNonFatalLogger.swift`). Some non-fatal reports from `VPNConfigurationService.swift` attach the configuration response of the backend. |
| Adapty | `Adapty`, `AdaptyUI` | Purchases and paywalls. Receives the account id, the account email, the AppsFlyer id and the AppsFlyer attribution data (`SubscriptionService.swift`). |
| AppsFlyer | `AppsFlyerLib` | Install attribution and invite links. The advertising identifier is disabled, the app does not ask for the tracking permission and sets no customer user id (`AppsFlyerConfigurator.swift`). `Info.plist` lists 50 SKAdNetwork identifiers. |
| Apple | StoreKit, APNs, Sign in with Apple | Purchases, push notifications, sign-in. |
| Cloudflare `1.1.1.1`, Google `8.8.8.8` | none (Xray DNS over HTTPS) | Only with the kill switch on: the host names the tunnel sends outside the VPN server or checks against a `geoip:` rule, from the user's own address (`BuiltInDNSRewriter.swift`). |

Other facts:

| Fact | Where |
|---|---|
| Kill switch off by default, IPv6 into the tunnel (the servers have none), DNS to `8.8.4.4` and `1.1.1.1` inside the tunnel, sniffing of host names | [How the tunnel works](#how-the-tunnel-works) |
| With the kill switch on, the extension resolves the hosts routed outside the VPN server (the backend's API hosts, Bypass countries) and the names checked against a `geoip:` rule with DNS over HTTPS to `1.1.1.1` (Cloudflare), then `8.8.8.8` (Google), from the user's own address; never with the system resolver. With it off, the system resolver answers these as before | [How the tunnel works](#how-the-tunnel-works), `BuiltInDNSRewriter.swift` |
| Credentials for Face ID or Touch ID sign-in are stored in the Keychain | `ServiceLayer/BiometricService` |
| The environment file, with its keys, is readable inside every built app | `Scripts/bundle_env.sh` |
| Pulse records the app's own network requests on the device for the debug menu, in every build configuration | `CoreLayer/Configurators/PulseConfigurator.swift` |
| The Firebase package resolves `GoogleAppMeasurement` as a dependency. No target links a Firebase Analytics product | `Package.resolved`, `dualityvpn.xcodeproj` |

There is no `SECURITY.md` in this repository.

## Documentation

| File | Subject |
|---|---|
| [docs/CODESTYLE.md](docs/CODESTYLE.md) | Layers, MVVM, dependency injection, naming, code generation |
| [docs/PHASE2_LIBXRAY_SOCKET_BINDING.md](docs/PHASE2_LIBXRAY_SOCKET_BINDING.md) | The libXray patch for per-socket interface binding and how the framework is built |
| [docs/NETWORK_SWITCH_TESTING.md](docs/NETWORK_SWITCH_TESTING.md) | On-device test of the Wi-Fi to cellular reconnect |
| [docs/E2E_TESTING.md](docs/E2E_TESTING.md) | How the UI test flows are run |
| [docs/E2E_COVERAGE.md](docs/E2E_COVERAGE.md) | Which user flows the UI tests cover |

## Licence

[GPL-3.0](LICENSE).

The licence covers the code. The Duality VPN name, logo and artwork are not licensed under it;
the illustrations are licensed from a third party and are not in this repository.

The app links the Firebase, Google Sign-In, Adapty and AppsFlyer SDKs, which are under their own
terms. [LICENSE.EXCEPTIONS](LICENSE.EXCEPTIONS) holds the additional permissions under section 7
of the GPL: linking with those SDKs, and distribution through an application store.

The fonts in `Sources/App/Resources/Fonts/` (Open Sans, Space Mono) are under the SIL Open Font
License 1.1, in [Sources/App/Resources/Fonts/OFL.txt](Sources/App/Resources/Fonts/OFL.txt).

Distribution through the App Store is done by the copyright holder; the GPL text applies to the
source.
