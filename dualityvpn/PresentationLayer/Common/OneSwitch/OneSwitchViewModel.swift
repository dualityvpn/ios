import Foundation

final class OneSwitchViewModel: ObservableObject {
    @Published var text: String
    let description: String
    @Published var isOn: Bool
    @Published var isEnabled: Bool
    
    init(text: String, description: String, isOn: Bool, isEnabled: Bool = true) {
        self.text = text
        self.description = description
        self.isOn = isOn
        self.isEnabled = true
    }
}
