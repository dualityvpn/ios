import LibXray

private struct RunXrayRequest: Codable {
    var datDir: String? // Geoip, geosite files
    var configPath: String? // Main xtls configuration
    var maxMemory: Int64? // 50 * 1024 * 1024
}

private struct APIErrorResponse: Decodable {
    let success: Bool
    let error: String?
}

final class XTLSRunner {
    func start(configuration: String, tunnelSettings: TunnelSettings) async throws {
        guard let data = configuration.data(using: .utf8) else {
            nonFatalError(message: "fail start leaf")
            throw PacketTunnelProviderError.configFileNotExists
        }
        try data.write(to: tunnelSettings.xrayConfigurationFileURL)
        let request = RunXrayRequest(
            datDir: Bundle.main.resourcePath,
            configPath: tunnelSettings.xrayConfigurationFileURL.path,
            maxMemory: 50 * 1024 * 1024
        )
    
        let jsonData = try JSONEncoder().encode(request)
        let base64String = jsonData.base64EncodedString()
        let output = LibXrayRunXray(base64String)
        try validateError(string: output.fromBase64() ?? "")
    }
    
    func stop() {
        LibXrayStopXray()
    }

    /// Whether the xray core currently reports itself as running.
    ///
    /// `LibXrayStopXray()` is not guaranteed to have fully torn xray down by the
    /// time it returns, so a restart polls this to wait until the previous
    /// instance is actually gone before starting a new one — avoiding a
    /// "xray already running" / port-clash on the SOCKS inbound.
    var isRunning: Bool {
        LibXrayGetXrayState()
    }
    
    private func validateError(string: String) throws {
        let data = string.data(using: .utf8)
        
        guard let data = data else {
            throw PacketTunnelProviderError.xtlsError("Invalid JSON string encoding")
        }
        
        let decoder = JSONDecoder()
        let response = try decoder.decode(APIErrorResponse.self, from: data)
        if !response.success {
            throw PacketTunnelProviderError.xtlsError(response.error ?? "")
        }
    }
}

private extension String {
    func fromBase64() -> String? {
        guard let data = Data(base64Encoded: self) else {
            return nil
        }
        
        return String(data: data, encoding: .utf8)
    }
}

