import Foundation
import Logger
import Pulse
import Logging
import SubscriptionService


func logError(message: String, error: Error) {
    switch error {
    case is SubscriptionServiceError:
        return
    default: break
    }
    
    
    logNonFatal(message, info: ["error": error.localizedDescription])
}

func logNonFatal(
    _ message: String,
    info: [String: String] = [:],
    file: StaticString = #file,
    function: String = #function,
    line: UInt = #line
) {
    AssertionLogger.shared.log(
        message,
        info: info,
        file: "\(file)",
        function: function,
        line: line
    )
}

extension AssertionLogger {
    @inlinable
    public func log(
        _ message: String,
        info: [String: String] = [:],
        file: String = #file,
        function: String = #function,
        line: UInt = #line
    ) {
        let domain = URL(string: file)?.deletingPathExtension().lastPathComponent ?? function
        log(message, level: .info ,domain: domain, info: info, file: file, function: function, line: line)
    }
}
