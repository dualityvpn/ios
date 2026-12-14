import SwiftUI

struct WebContentView: View {
    let url: URL
    @State private var isSharePresented: Bool = false

    var body: some View {
        WebView(url: url)
#if os(iOS)
            .navigationBarTitle("Web View", displayMode: .inline)
            .navigationBarItems(
                trailing:
                    Button(
                        action: { isSharePresented.toggle() },
                        label: {
                            Text("Export")
                        }
                    )
            )
            .sheet(isPresented: $isSharePresented) {
                ActivityViewController(activityItems: [url])
            }
#elseif os(macOS)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Text("Web View")
                        .font(.headline)
                }
                ToolbarItem(placement: .automatic) {
                    Button("Export") {
                        isSharePresented.toggle()
                    }
                }
            }
            .sheet(isPresented: $isSharePresented) {
                ActivityViewController(activityItems: [url])
            }
#endif
    }
}
