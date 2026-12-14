//
//  EndpointFallbackInterceptor.swift
//  dualityvpn
//

import Alamofire
import Foundation

final class EndpointFallbackInterceptor: RequestInterceptor {
    private let lock = NSLock()

    func adapt(_ urlRequest: URLRequest, for session: Session, completion: @escaping (Result<URLRequest, Error>) -> Void) {
        var request = urlRequest
        if let originalURL = urlRequest.url {
            lock.lock()
            let endpoint = defaultEndpoint.wrappedValue
            lock.unlock()
            request.url = replaceHost(in: originalURL, with: endpoint)
        }
        completion(.success(request))
    }

    func retry(_ request: Request, for session: Session, dueTo error: Error, completion: @escaping (RetryResult) -> Void) {
        // Switch hosts only on transport-level failures. We can't gate this on
        // `request.response == nil`: URLSessionTask.response is set as soon as
        // the server sends headers, so a stalled body that hits -1001 will look
        // like "we got a response" even though the host is effectively dead.
        guard isTransportFailure(error) else {
            completion(.doNotRetry)
            return
        }

        let endpoints = AppConfig.stored.apiEndpoints

        guard endpoints.count > 1 else {
            completion(.doNotRetryWithError(error))
            return
        }

        guard request.retryCount < endpoints.count - 1 else {
            completion(.doNotRetryWithError(error))
            return
        }

        lock.lock()
        let currentEndpoint = defaultEndpoint.wrappedValue
        let currentIndex = endpoints.firstIndex(of: currentEndpoint) ?? 0
        let nextIndex = (currentIndex + 1) % endpoints.count
        let nextEndpoint = endpoints[nextIndex]

        guard nextEndpoint.host != currentEndpoint.host || nextEndpoint != currentEndpoint else {
            lock.unlock()
            completion(.doNotRetryWithError(error))
            return
        }

        defaultEndpoint.wrappedValue = nextEndpoint
        lock.unlock()

        logNonFatal("Endpoint fallback switch", info: [
            "from": currentEndpoint.absoluteString,
            "to": nextEndpoint.absoluteString,
            "retryCount": "\(request.retryCount)",
            "errorCode": "\((error as NSError).code)",
            "errorDomain": (error as NSError).domain
        ])

        completion(.retry)
    }

    private func isTransportFailure(_ error: Error) -> Bool {
        let underlying: NSError = {
            if let af = error as? AFError, let inner = af.underlyingError as NSError? {
                return inner
            }
            return error as NSError
        }()

        guard underlying.domain == NSURLErrorDomain else { return false }

        switch underlying.code {
        case NSURLErrorTimedOut,                    // -1001
             NSURLErrorCannotFindHost,              // -1003
             NSURLErrorCannotConnectToHost,         // -1004
             NSURLErrorNetworkConnectionLost,       // -1005
             NSURLErrorDNSLookupFailed,             // -1006
             NSURLErrorNotConnectedToInternet,      // -1009
             NSURLErrorSecureConnectionFailed,      // -1200
             NSURLErrorServerCertificateUntrusted,  // -1202
             NSURLErrorServerCertificateHasBadDate, // -1201
             NSURLErrorServerCertificateNotYetValid,// -1204
             NSURLErrorClientCertificateRejected,   // -1205
             NSURLErrorClientCertificateRequired:   // -1206
            return true
        default:
            return false
        }
    }

    private func replaceHost(in url: URL, with newBase: URL) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let newHost = newBase.host else {
            return url
        }
        components.scheme = newBase.scheme
        components.host = newHost
        components.port = newBase.port
        return components.url ?? url
    }
}
