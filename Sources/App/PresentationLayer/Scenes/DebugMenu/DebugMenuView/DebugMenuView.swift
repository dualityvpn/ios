import SwiftUI
import PulseUI
import Pulse
import CoreLayer
import StoreKit

struct DebugMenuView: View {
    @ObservedObject var viewModel: DebugViewModel
    
    @State var isPulsePresented = false
    @State var isAccessLogsPresented = false
    @State var isErrorLogsPresented = false
    @State var isPingPresented = false
    
    var body: some View {
        VStack {
            Spacer.fixedHeight(20)
            OneButton(text: "Network requests log") {
                isPulsePresented.toggle()
            }
            Spacer.fixedHeight(16)
            OneButton(text: "Ping requests log") {
                isPingPresented.toggle()
            }
            Spacer.fixedHeight(16)
            OneButton(text: "xray access") {
                #if os(macOS)
                NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: GlobalConstants.XTLSLogs.accessLogURL.path)
                #else
                isAccessLogsPresented.toggle()
                #endif
            }
            Spacer.fixedHeight(16)
            OneButton(text: "xray errors") {
#if os(macOS)
                NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: GlobalConstants.XTLSLogs.errorLogURL.path)
#else
                isErrorLogsPresented.toggle()
#endif
            }
            Spacer.fixedHeight(16)
            OneButton(text: "Remove logs") {
                viewModel.removeLog()
            }.disabled(!VPNInteractor.shared.connectionStatus.isDisconnected)
            Spacer.fixedHeight(16)
#if os(iOS)
            OneButton(text: "Subscriptions (sandbox)") {
                if let window = UIApplication.shared.connectedScenes.first {
                    Task {
                        do {
                            try await AppStore.showManageSubscriptions(in: window as! UIWindowScene)
                        } catch {
                            print(error)
                        }
                    }
                }
            }
#endif
            Spacer()
        }
        .padding()
        .sheet(isPresented: $isPulsePresented) {
            NavigationView {
                ConsoleView(store: networkStore)
            }
#if os(iOS)
            .navigationViewStyle(.stack)
#elseif os(macOS)
            .frame(width: 900, height: 600)
#endif
        }
        .sheet(isPresented: $isAccessLogsPresented) {
            NavigationView {
                WebContentView(url: GlobalConstants.XTLSLogs.accessLogURL)
            }
#if os(iOS)
            .navigationViewStyle(.stack)
#elseif os(macOS)
            .frame(width: 900, height: 600)
#endif
        }
        .sheet(isPresented: $isErrorLogsPresented) {
            NavigationView {
                WebContentView(url: GlobalConstants.XTLSLogs.errorLogURL)
            }
#if os(iOS)
            .navigationViewStyle(.stack)
#elseif os(macOS)
            .frame(width: 900, height: 600)
#endif
        }
        .sheet(isPresented: $isPingPresented) {
            NavigationView {
                if let store = viewModel.pingStore {
                    ConsoleView(store: store)
                }
                
            }
#if os(iOS)
            .navigationViewStyle(.stack)
#elseif os(macOS)
            .frame(width: 900, height: 600)
#endif
        }
    }
}

#Preview {
    DebugMenuView(viewModel: .init())
}
