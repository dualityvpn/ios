import SwiftUI

struct GradientBackgroundModifier: ViewModifier {
    let image: Image?

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Asset.BackgroundColor.startGradient.swiftUIColor, location: 0.0),
                            .init(color: Asset.BackgroundColor.startGradient.swiftUIColor, location: 0.5),
                            .init(color: Asset.BackgroundColor.endGradient.swiftUIColor, location: 1.0)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    if let image {
                        image
                            .resizable()
                    }
                }
                .ignoresSafeArea()
            }
    }
    
}
