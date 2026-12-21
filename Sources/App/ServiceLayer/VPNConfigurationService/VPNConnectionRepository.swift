import Foundation

enum VPNConnectionAttemptError: Error {
    /// The tunnel came up, but the connection check through it failed
    case tunnelNotVerified
}

protocol VPNConnectionRepositoryProtocol {
    /// Requests the configuration of `server` and connects with it; returns the configuration the tunnel runs.
    func connect(to server: RemoteVPNServer, routing: UserRoutingModel?) async throws -> ConfigWithOutbound
}

/// Requests a configuration and connects with it. The configuration version comes from
/// `VPNConfigurationVersionPolicy`: when the enhanced configuration does not connect, the
/// previous one is requested once and connected with.
final class VPNConnectionRepository: VPNConnectionRepositoryProtocol {
    private let configurationService: VPNConfigurationService
    private let interactor: VPNInteractor
    private let versionPolicy: VPNConfigurationVersionPolicyProtocol

    init(
        configurationService: VPNConfigurationService,
        interactor: VPNInteractor,
        versionPolicy: VPNConfigurationVersionPolicyProtocol
    ) {
        self.configurationService = configurationService
        self.interactor = interactor
        self.versionPolicy = versionPolicy
    }

    func connect(to server: RemoteVPNServer, routing: UserRoutingModel?) async throws -> ConfigWithOutbound {
        let version = versionPolicy.firstVersion
        do {
            return try await connect(to: server, routing: routing, version: version)
        } catch {
            let failure = VPNConnectionFailure(error)
            guard !Task.isCancelled,
                  let fallback = versionPolicy.fallbackVersion(after: failure, of: version) else {
                throw error
            }
            logNonFatal("Connecting with the previous configuration", info: ["failure": String(describing: failure)])
            return try await connect(to: server, routing: routing, version: fallback)
        }
    }

    private func connect(
        to server: RemoteVPNServer,
        routing: UserRoutingModel?,
        version: VPNConfigurationVersion
    ) async throws -> ConfigWithOutbound {
        let config = try await configurationService.getServerConfig(server, routing: routing, version: version)

        switch try await interactor.connectVerifying(config: config, fromShortCut: false) {
        case .verified:
            versionPolicy.didConnect(with: version)
        case .unverified:
            // The last version to try keeps the tunnel up, as a connect did before the fallback
            if version.fallback != nil {
                try await interactor.disconnect()
                throw VPNConnectionAttemptError.tunnelNotVerified
            }
        }
        return config
    }
}
