import Lottie
import SwiftUI

enum LottieConstant: String {
    case loading = "loading_animation"
}

struct LottieView: UIViewRepresentable {
    var animationName: LottieConstant
    var loopMode: LottieLoopMode = .loop
    var animationSpeed: CGFloat = 1.0
    @Binding var isPlaying: Bool
    

    private let animationView = LottieAnimationView()

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        
        animationView.animation = LottieAnimation.named(animationName.rawValue)
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = loopMode
        animationView.animationSpeed = animationSpeed
        animationView.translatesAutoresizingMaskIntoConstraints = false
        animationView.play()
        
        
        view.addSubview(animationView)

        NSLayoutConstraint.activate([
            animationView.widthAnchor.constraint(equalTo: view.widthAnchor),
            animationView.heightAnchor.constraint(equalTo: view.heightAnchor)
        ])

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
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
