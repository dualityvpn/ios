import SwiftUI
import StoreKit
#if os(macOS)
import AppKit
#endif

struct RefundView: View {
    @State private var transactions: [StoreKit.Transaction] = []
    
    var body: some View {
        NavigationView {
            List(transactions, id: \.id) { tx in
                Button {
#if os(iOS)
                    // iOS: grab the active UIWindowScene
                    guard let scene = UIApplication.shared
                        .connectedScenes
                        .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene else { return }
                    Task {
                        do {
                            try await StoreKit.Transaction.beginRefundRequest(for: tx.id, in: scene)
                        } catch {
                            print("Refund failed:", error)
                        }
                    }
#elseif os(macOS)
                    // macOS: grab the key window’s view controller
                    guard
                        let controller = NSApp.keyWindow?.contentViewController
                    else { return }
                    Task {
                        do {
                            try await StoreKit.Transaction.beginRefundRequest(for: tx.id, in: controller)
                        } catch {
                            print("Refund failed:", error)
                        }
                    }
#else
                    print("Refund not supported on this platform")
#endif
                } label: {
                    VStack(alignment: .leading) {
                        Text(tx.productID)
                        Text(tx.purchaseDate.formatted())
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Transactions")
            .task { await loadAllTransactions() }
        }
    }
    
    func loadAllTransactions() async {
        var allTx: [StoreKit.Transaction] = []
        for await result in StoreKit.Transaction.all {
            if case let .verified(tx) = result {
                allTx.append(tx)
            }
        }
        transactions = allTx
    }
}
