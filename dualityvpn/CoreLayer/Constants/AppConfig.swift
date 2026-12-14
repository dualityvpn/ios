//
//  AppConfig.swift
//  dualityvpn
//

import Foundation
import UserDefaults

struct AppConfig: Codable, Equatable {
    let touchEndpoint: URL
    let apiEndpoints: [URL]
    let connectionConfigURL: URL
    let endpointStoreKey: String

    // MARK: - Stored Config (persisted to UserDefaults)

    static var stored: AppConfig {
        get { storedConfig.wrappedValue }
        set {
            if storedConfig.wrappedValue == newValue {
                return
            }
            storedConfig.wrappedValue = newValue
            
            newValue.apiEndpoints.first.map {
                defaultEndpoint.wrappedValue = $0
                NotificationCenter.default.post(name: .endpointUpdate, object: nil)
            }
        }
    }

    private static var storedConfig = DualityUserDefaults(
        defaultForEnvironment.endpointStoreKey + "app_config",
        defaultValue: defaultForEnvironment
    )

    // MARK: - Default Config (from the environment file of the build)

    /// The addresses come from the environment file (`BackendEndpoints`); none is written in
    /// the source.
    static let defaultForEnvironment: AppConfig = {
        do {
            let endpoints = try ServicesDI.shared.backendEndpoints.get()

            return AppConfig(
                touchEndpoint: endpoints.touchEndpoint,
                apiEndpoints: endpoints.apiEndpoints,
                connectionConfigURL: endpoints.connectionConfigURL,
                endpointStoreKey: endpointStoreKey(for: endpoints.environment)
            )
        } catch {
            print("Backend addresses are not available: \(error)")
            logNonFatal("Backend addresses are not available", info: ["error": "\(error)"])

            return AppConfig(
                touchEndpoint: unconfiguredEndpoint,
                apiEndpoints: [unconfiguredEndpoint],
                connectionConfigURL: unconfiguredEndpoint,
                endpointStoreKey: "remote_endpoint_url_unconfigured"
            )
        }
    }()

    private static func endpointStoreKey(for environment: BackendEndpoints.Environment) -> String {
        switch environment {
        case .dev:
            return "remote_endpoint_url_dev_v2"
        case .prod:
            return "remote_endpoint_url_prod_v2"
        }
    }

    /// Address of a build without backend addresses. `.invalid` is a reserved top-level domain
    /// that never resolves (RFC 2606), so every request to it fails in the network layer.
    private static let unconfiguredEndpoint = URL(string: "https://backend-not-configured.invalid")!
}
