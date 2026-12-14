import SwiftUI

@MainActor
struct RoutingSelectionView<Item: LocationSelectedItem>: View {
    @ObservedObject var viewModel: RoutingSelectionViewModel
    @Environment(\.dismiss) var dismiss
    @State private var expandedRuleIDs: Set<String> = []
    let onSelect: (Item) -> Void
    
    var body: some View {
        ScrollView {
            Spacer.fixedHeight(8)
            VStack(spacing: 28) {
                section(
                    name: nil,
                    content: locations
                )
                Spacer()
            }
        }
        .padding(16)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
        
    }
    
    @ViewBuilder
    private func locations() -> some View {
        ForEach(viewModel.itemsInformation) { item in
            Button(action: {
                onSelect(item.item as! Item)
                dismiss.callAsFunction()
            }, label: {
                item
                    .item
                    .view()
                    .eraseToAnyView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            })
            .buttonStyle(.plain)
        }
    }
    
    @ViewBuilder
    private func section<Content: View>(
        name: String?,
        description: String? = nil,
        accessability: (() -> AnyView)? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                HStack {
                    if let name {
                        OneText(text: name, style: .openSansSemiBold)
                    }
                    Spacer()
                    if let accessability {
                        accessability()
                    }
                }
            }
            if let description {
                OneText(text: description, style: .bodyRegular)
                    .multilineTextAlignment(.leading)
            }
            content()
        }
    }
}
