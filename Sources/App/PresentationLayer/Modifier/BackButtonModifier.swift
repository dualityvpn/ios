import SwiftUI

struct CustomBackButton: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    
    var title: String
    var color: Color
    
    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Image(asset: Asset.Images.backNavigation)
                                .font(.system(size: 17, weight: .semibold))
                            Text(title)
                        }
                        .foregroundColor(color)
                    }
                }
            }
    }
}

extension View {
    func whiteBackButton() -> some View {
        self.modifier(CustomBackButton(title: Loc.Navigation.back, color: Asset.TextColor.white.swiftUIColor))
    }
    func blackBackButton() -> some View {
        self.modifier(CustomBackButton(title: Loc.Navigation.back, color: Asset.BackgroundColor.blackPrimary.swiftUIColor))
    }
}
