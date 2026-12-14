import SwiftUI

protocol DropDownItem: Identifiable {
    @ViewBuilder
    func view() -> any View
}
