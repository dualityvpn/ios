import SwiftUI

extension WindowGroup {
    init<W: Identifiable, C: View>(_ titleKey: LocalizedStringKey, uniqueWindow: W, @ViewBuilder content: @escaping () -> C)
    where W.ID == String, Content == PresentedWindowContent<String, C> {
        self.init(titleKey, id: uniqueWindow.id, for: String.self) { _ in
            content()
        } defaultValue: {
            uniqueWindow.id
        }
    }
}

extension OpenWindowAction {
    func callAsFunction<W: Identifiable>(_ window: W) where W.ID == String {
        self.callAsFunction(id: window.id, value: window.id)
    }
}
