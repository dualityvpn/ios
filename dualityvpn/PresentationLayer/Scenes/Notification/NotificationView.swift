import SwiftUI

struct NotificationView: View {
    @ObservedObject var viewModel: NotificationViewModel
    
    init(viewModel: NotificationViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 56) {
            OneSwitchView<EmptyView?>(viewModel: viewModel.localNetworkSettings, additionalContent: nil)
            Spacer()
        }
        .padding(.horizontal)
        .onAppear {
            viewModel.bind()
        }
        .navigationTitle(Loc.Network.title)
        
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }
}
