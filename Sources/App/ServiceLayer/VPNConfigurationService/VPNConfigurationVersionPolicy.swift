import Alamofire
import Foundation
import NetworkLayer

/// The configuration a connect requests from the backend.
enum VPNConfigurationVersion: Equatable {
    /// `/v4/vpn/config`: the enhanced configuration, with a uTLS fingerprint in the TLS settings
    case enhanced
    /// `/v3/vpn/config`: the previous configuration, same request and response
    case previous

    var apiVersion: APIVersion {
        switch self {
        case .enhanced: .v4
        case .previous: .v3
        }
    }

    /// The version to connect with when this one does not connect
    var fallback: VPNConfigurationVersion? {
        switch self {
        case .enhanced: .previous
        case .previous: nil
        }
    }
}

/// Why a connect with one configuration version failed, as far as the choice of the version goes.
enum VPNConnectionFailure: Equatable {
    /// The configuration request did not get the backend's answer: a transport error, an HTTP
    /// error without the backend's error body (an answer of a proxy), a malformed configuration
    case configurationUnavailable
    /// The tunnel came up but the connection check through it failed, or it did not connect in time
    case tunnelNotWorking
    /// 401 or a failed token refresh
    case authentication
    /// An error the backend reported in its error body: limits, subscription, account state
    case backend
    /// The device has no internet connection
    case offline
    /// The user cancelled the connect or left the app
    case userAction
    /// Anything else, e.g. the VPN profile could not be saved
    case other

    init(_ error: Error) {
        switch error {
        case is ErrorModel:
            self = .backend
        case let error as NetworkError:
            self = error == .noInternet ? .offline : .configurationUnavailable
        case let error as AFError:
            self = Self(error)
        case let error as URLError:
            self = Self(error)
        case VPNConfigurationServiceError.wrongOutboundsSetttings:
            self = .configurationUnavailable
        case VPNConnectionAttemptError.tunnelNotVerified, TCPConnectionError.timeout:
            self = .tunnelNotWorking
        case TCPConnectionError.inactiveApp, VPNManagerError.explicitlyCancelled, is CancellationError:
            self = .userAction
        default:
            self = .other
        }
    }

    private init(_ error: AFError) {
        if error.isExplicitlyCancelledError {
            self = .userAction
        } else if error.responseCode == 401
                    || error.underlyingError is JWTAuthenticatorError
                    || error.underlyingError is AuthenticationError {
            self = .authentication
        } else if error.responseCode != nil {
            // The backend's own errors arrive as `ErrorModel`; a status without one comes from elsewhere
            self = .configurationUnavailable
        } else if let urlError = error.underlyingError as? URLError {
            self = Self(urlError)
        } else {
            self = .other
        }
    }

    private init(_ error: URLError) {
        switch error.code {
        case .notConnectedToInternet, .dataNotAllowed, .internationalRoamingOff:
            self = .offline
        case .cancelled:
            self = .userAction
        default:
            self = .configurationUnavailable
        }
    }

    /// Whether the previous configuration may connect where this attempt did not
    var allowsFallback: Bool {
        switch self {
        case .configurationUnavailable, .tunnelNotWorking:
            true
        case .authentication, .backend, .offline, .userAction, .other:
            false
        }
    }
}

protocol VPNConfigurationVersionPolicyProtocol: AnyObject {
    /// The version a connect starts with
    var firstVersion: VPNConfigurationVersion { get }

    /// The version to connect with after `failure` of a connect with `version`; nil when the failure stands
    func fallbackVersion(after failure: VPNConnectionFailure, of version: VPNConfigurationVersion) -> VPNConfigurationVersion?

    /// Records a connection with `version` whose check passed
    func didConnect(with version: VPNConfigurationVersion)
}

/// Connects start with the enhanced configuration. Once it failed and the previous one connected,
/// later connects of this process start with the previous one. Kept in memory only: the next
/// launch tries the enhanced configuration again.
final class VPNConfigurationVersionPolicy: VPNConfigurationVersionPolicyProtocol {
    private let lock = NSLock()
    private var startsWithPrevious = false

    var firstVersion: VPNConfigurationVersion {
        lock.withLock { startsWithPrevious ? .previous : .enhanced }
    }

    func fallbackVersion(after failure: VPNConnectionFailure, of version: VPNConfigurationVersion) -> VPNConfigurationVersion? {
        guard failure.allowsFallback else { return nil }
        return version.fallback
    }

    func didConnect(with version: VPNConfigurationVersion) {
        guard version == .previous else { return }
        lock.withLock { startsWithPrevious = true }
    }
}
