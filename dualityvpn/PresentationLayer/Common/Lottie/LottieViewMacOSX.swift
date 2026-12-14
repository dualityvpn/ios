import Lottie
import SwiftUI

enum LottieConstant: String {
    case loading = "loading_animation"
    
    var size: CGSize {
        switch self {
        case .loading:
            return CGSize(width: 200, height: 200)
        }
    }
}

struct LottieView: NSViewRepresentable {
    var animationName: LottieConstant
    var loopMode: LottieLoopMode = .loop
    var animationSpeed: CGFloat = 1.0
    @Binding var isPlaying: Bool

    private let animationView = LottieAnimationView()

    typealias NSViewType = NSView

    func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)

        animationView.animation = LottieAnimation.named(animationName.rawValue)
        animationView.loopMode = loopMode
        animationView.animationSpeed = animationSpeed
        animationView.translatesAutoresizingMaskIntoConstraints = false
        animationView.play()

        view.addSubview(animationView)

        NSLayoutConstraint.activate([
            animationView.widthAnchor.constraint(equalToConstant: animationName.size.width),
            animationView.heightAnchor.constraint(equalToConstant: animationName.size.height),
            animationView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            animationView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        if isPlaying {
            startAnimation()
        } else {
            stopAnimation()
        }
    }

    func startAnimation() {
        if !animationView.isAnimationPlaying {
            animationView.play()
        }
    }

    func stopAnimation() {
        animationView.stop()
    }
}
