import Foundation
import AppIntents

struct TurnOffIntent: AppIntent {
    static var title: LocalizedStringResource = "Disable VPN"
    static var description = IntentDescription("Turn off VPN")
    
    @MainActor
    func perform() async throws -> some IntentResult {
        try? await VPNInteractor.shared.disconnect()
        return .result()
    }
}
