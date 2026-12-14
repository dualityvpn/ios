import SwiftUI

struct LoadingView: View {
    var body: some View {
        ZStack {
            Color(asset: Asset.BackgroundColor.startGradient)
                .opacity(0.5)
            LottieView(animationName: .loading, animationSpeed: 0.5, isPlaying: .constant(true))
                .frame(width: 200, height: 200)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    LoadingView()
        .background(.black)
}
