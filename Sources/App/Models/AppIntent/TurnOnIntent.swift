import AppIntents

struct TurnOnIntent: AppIntent {
    static var title: LocalizedStringResource = "Enable VPN"
    static var description = IntentDescription("Turn on VPN")
    
    @MainActor
    func perform() async throws -> some IntentResult {
        guard let config: ConfigWithOutbound = GlobalUserDefaults.lastTunnelConfigUserDefaults.wrappedValue else { return .result() }
        try? await VPNInteractor.shared.connect(config: config, fromShortCut: true)
        return .result()
    }
}
