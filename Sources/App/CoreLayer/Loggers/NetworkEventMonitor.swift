import Pulse
import Foundation
import Alamofire

enum TypeLogging {
    case network
    case ping
}

let networkStore = try! LoggerStore(
    storeURL: GlobalConstants.networkStoreFileURL,
    options: .create
)

let pingStore = try! LoggerStore(
    storeURL: GlobalConstants.pingStoreFileURL,
    options: .create
)


public struct NetworkLoggerEventMonitor: EventMonitor {
    var logger: NetworkLogger?
    
    init(type: TypeLogging = .network) {
        switch type {
        case .network:
            logger = NetworkLogger(store: networkStore)

        case .ping:
            logger = NetworkLogger(store: pingStore)
        }
    }
    
    public func request(_ request: Request, didCreateTask task: URLSessionTask) {
        logger?.logTaskCreated(task)
    }
    
    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        logger?.logDataTask(dataTask, didReceive: data)
    }
    
    public func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
        logger?.logTask(task, didFinishCollecting: metrics)
    }
    
    public func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        logger?.logTask(task, didCompleteWithError: error)
    }
}
