import SwiftUI

@available(iOS 13.0, macOS 10.15, *)
struct ActivityViewController: View {
    
    var activityItems: [Any]
    
    // The `applicationActivities` is only available on iOS
#if os(iOS)
    var applicationActivities: [UIActivity]? = nil
#endif
    
    var body: some View {
#if os(iOS)
        ActivityViewControllerRepresentable(activityItems: activityItems, applicationActivities: applicationActivities)
#elseif os(macOS)
        ActivityViewControllerMac(activityItems: activityItems)
#endif
    }
}

#if os(iOS)
import UIKit

struct ActivityViewControllerRepresentable: UIViewControllerRepresentable {
    
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil
    
    func makeUIViewController(context: UIViewControllerRepresentableContext<ActivityViewControllerRepresentable>) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: UIViewControllerRepresentableContext<ActivityViewControllerRepresentable>) {}
}

#elseif os(macOS)
import AppKit

struct ActivityViewControllerMac: NSViewRepresentable {
    
    var activityItems: [Any]
  
    
    func updateNSView(_ nsView: NSView, context: Context) {}
    
    func share() {
        let picker = NSSharingServicePicker(items: activityItems)
        if let window = NSApplication.shared.windows.first {
            picker.show(relativeTo: .zero, of: window.contentView!, preferredEdge: .minY)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    class Coordinator: NSObject {
        var parent: ActivityViewControllerMac
        
        init(parent: ActivityViewControllerMac) {
            self.parent = parent
        }
        
        @objc func shareContent() {
            parent.share()
        }
    }
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)
        DispatchQueue.main.async {
            self.share()
        }
        return view
    }
}
extension View {
    func showSharingPicker(items: [Any]) {
        let picker = NSSharingServicePicker(items: items)
        if let window = NSApplication.shared.windows.first,
           let contentView = window.contentView {
            picker.show(relativeTo: .zero, of: contentView, preferredEdge: .minX)
        }
    }
}

#endif
