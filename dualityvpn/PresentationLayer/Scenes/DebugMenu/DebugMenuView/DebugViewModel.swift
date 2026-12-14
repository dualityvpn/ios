import Foundation
import CoreLayer
import Pulse

final class DebugViewModel: ObservableObject {
    
    var pingStore: LoggerStore?
    
    init() {
        do {
            pingStore = try LoggerStore(storeURL: GlobalConstants.pingStoreFileURL, options: .readonly)
        } catch {
            logNonFatal("failed read ping store")
        }
    }
    
    func removeLog() {
        try? FileManager.default.removeItem(at: GlobalConstants.XTLSLogs.accessLogURL)
        try? FileManager.default.removeItem(at: GlobalConstants.XTLSLogs.errorLogURL)
    }
}
