import AppIntents

struct AppShortcutProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: TurnOnIntent(),
            phrases: [
                "\(.applicationName) Enable VPN"
            ],
            shortTitle: "Enable VPN",
            systemImageName: "lightbulb.max.fill"
        )
        
        AppShortcut(
            intent: TurnOffIntent(),
            phrases: [
                "\(.applicationName) Disable VPN"
            ],
            shortTitle: "Disable VPN",
            systemImageName: "lightbulb"
        )
    }
}
