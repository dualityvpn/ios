import SwiftUI

extension View {
    func alertView(isShowing: Binding<Bool>, title: String, description: String? = nil, buttons: [OneAlertButtonModel], needCloseOnTap: Bool = true) -> some View {
        ZStack {
            self
                .zIndex(0)
            if isShowing.wrappedValue {
                OneAlert(
                    title: title,
                    description: description,
                    buttons: buttons,
                    isShowing: isShowing,
                    needCloseOnTap: needCloseOnTap
                )
                .zIndex(1)
            }
        }
    }
    
    func eraseToAnyView() -> AnyView {
        .init(self)
    }
    
    func embedInNavigation() -> some View {
        NavigationView { self }
    }
}

extension View {
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    
    @ViewBuilder
    func `if`<TrueContent: View, FalseContent: View>(
        _ condition: Bool,
        if ifTransform: (Self) -> TrueContent,
        else elseTransform: (Self) -> FalseContent
    ) -> some View {
        if condition {
            ifTransform(self)
        } else {
            elseTransform(self)
        }
    }
    
    @ViewBuilder
    func ifLet<V, Transform: View>(
        _ value: V?,
        transform: (Self, V) -> Transform
    ) -> some View {
        if let value = value {
            transform(self, value)
        } else {
            self
        }
    }
}

extension View {
    func macOSButtonModifier() -> some View {
        self.buttonStyle(.borderless)
    }
}

extension View {
    @ViewBuilder
    func divided(condition: Bool = true) -> some View {
        if condition {
            self.modifier(DividedModifier())
        } else {
            self
        }
    }
}

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
            ZStack(alignment: alignment) {
                placeholder().opacity(shouldShow ? 1 : 0)
                self
            }
        }
}

extension View {
    func toast(manager: ToastAlertManager) -> some View {
        self.modifier(ToastOverlayModifier(toastManager: manager))
    }
    
    func gradientBackground(image: Image? = nil) -> some View {
        self.modifier(GradientBackgroundModifier(image: image))
    }
    
}
