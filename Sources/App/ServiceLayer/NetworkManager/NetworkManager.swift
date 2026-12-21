import Alamofire
import Foundation
import CoreLayer
import UserDefaults

enum NetworkError: Error {
    case noInternet, sslError, timeout, unknown
    
    var localizedDescription: String {
        switch self {
        case .noInternet:
            return Loc.NetworkError.noInternet
        case .sslError:
            return Loc.NetworkError.sslError
        case .timeout:
            return Loc.NetworkError.timeout
        case .unknown:
            return Loc.NetworkError.unknown
        }
    }
}

enum APIVersion: String {
    case v1
    case v2
    case v3
    case v4
}

extension URL {
    func version(_ version: APIVersion) -> URL {
        appending(path: version.rawValue)
    }
}

public var defaultEndpoint = UserDefault<URL>(
    AppConfig.stored.endpointStoreKey,
    defaultValue: AppConfig.stored.apiEndpoints[0],
    suiteName: GlobalConstants.appGroup
)
public var shouldNetworkBeMocked = false

struct EmptyRequest: Codable {}

enum RetryType {
    case none
    case timeout(Int)

    var interceptor: RequestInterceptor? {
        switch self {
        case .none:
            return nil
        case .timeout(let seconds):
            // Use Alamofire's built-in RetryPolicy with exponential backoff
            return RetryPolicy(
                retryLimit: UInt(seconds),
                exponentialBackoffBase: 2,
                exponentialBackoffScale: 0.5
            )
        }
    }
}

final class NetworkManager {
    let session: Session
    let jsonDecoder = JSONDecoder()
    
    init(
        interceptor: RequestInterceptor? = nil,
        requestTimeInterval: TimeInterval = 10,
        eventMonitor: EventMonitor = NetworkLoggerEventMonitor(),
        configuration: URLSessionConfiguration = .default
    ) {
        jsonDecoder.dateDecodingStrategy = .iso8601WithFractionalSeconds
        configuration.timeoutIntervalForRequest = requestTimeInterval
        
        let session = Session(
            configuration: configuration,
            interceptor: interceptor,
            eventMonitors: [eventMonitor]
        )
        self.session = session
    }
    
    func executeRequest<Model: Encodable>(
        url: String,
        method: HTTPMethod,
        parameters: Model = EmptyRequest(),
        encoder: ParameterEncoder
    ) async throws {
        
        let response = await session.request(url, method: method, parameters: parameters, encoder: encoder)
            .validate()
            .serializingDecodable(OneResponseModel<EmptyRequest?>.self)
            .response
        
        
        try validateError(response)
        
        guard let _ = response.data else {
            throw NetworkManagerError.responseIsEmpty
        }
    }
    
    func executeRequest<T: Codable & NetworkMockable, Model: Encodable>(
        url: String,
        method: HTTPMethod,
        parameters: Model = EmptyRequest(),
        encoder: ParameterEncoder,
        interceptor: RequestInterceptor? = nil
    ) async throws -> T {
        let response = await session.request(
            url,
            method: method,
            parameters: parameters,
            encoder: encoder,
            interceptor: interceptor
        )
            .validate()
            .serializingDecodable(OneResponseModel<T>.self, decoder: jsonDecoder)
            .response
        
        try validateError(response)
        
        guard let data = response.data else {
            throw NetworkManagerError.responseIsEmpty
        }
        let model = try jsonDecoder.decode(OneResponseModel<T>.self, from: data)
        
        guard let data = model.data else {
            throw NetworkManagerError.responseIsEmpty
        }
        
        return data
    }
    
    func executeRequest<Model: Encodable>(
        url: String,
        method: HTTPMethod,
        parameters: Model = EmptyRequest(),
        interceptor: RequestInterceptor? = nil
    ) async throws {
        let response = await session.request(
            url,
            method: method,
            parameters: parameters,
            interceptor: interceptor
        )
            .validate()
            .serializingData()
            .response
        
        try validateError(response)
        
        if let error = response.error {
            throw error
        }
    }
    
    func executeData<Model: Encodable>(
        url: String,
        method: HTTPMethod,
        parameters: Model = EmptyRequest(),
        encoder: ParameterEncoder,
        cache: CachedResponseHandler? = nil
    ) async throws -> Data {
        var request = session.request(url, method: method, parameters: parameters, encoder: encoder)
            
        if let cache {
            request = request.cacheResponse(using: cache)
        }
        
        let response = await request.validate()
            .serializingData()
            .response
        
        try validateError(response)
        
        guard let data = response.data else {
            throw NetworkManagerError.responseIsEmpty
        }
        
        return data
    }
    
    private func validateError<T: Decodable>(_ response: DataResponse<T, AFError>) throws {
        if let error = response.error {
            if error.responseCode == 401 {
                NotificationCenter.default.post(name: NetworkNotificationNames.unathorizedMessage, object: nil)
            }
            
            guard let data = response.data else {
               return try validateNetworkError(error: error)
            }
            
            print(String(data: data, encoding: .utf8)!)
            
            let structutedResponse = try? jsonDecoder.decode(OneResponseModel<EmptyRequest>.self, from: data)
            
            throw structutedResponse?.errors?.first ?? error
        }
    }
    private func validateNetworkError(error: AFError) throws {
        guard let nsError = error.underlyingError as? NSError else { throw error }
        
        switch nsError.code {
        case -1001: // time out
            throw NetworkError.timeout
        case -1009: // internet offline
            throw NetworkError.noInternet
        case -1200: // ssl error
            throw NetworkError.sslError
        default:
            throw error
        }
    }
}

extension JSONDecoder.DateDecodingStrategy {
    // Custom strategy using the new ParseStrategy API with ISO8601 and fractional seconds
    static var iso8601WithFractionalSeconds: JSONDecoder.DateDecodingStrategy {
        return .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            if let date = DateFormatter.customFormatWithMicroseconds.date(from: dateString) {
                return date
            }
            
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date format")
        }
    }
}

extension ParseStrategy where Self == Date.ISO8601FormatStyle {
    static var customWithMicroseconds: Date.ParseStrategy {
        return Date.ParseStrategy(format: "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'", timeZone: .gmt)
    }
}


extension DateFormatter {
    static let customFormatWithMicroseconds: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS'Z'"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()
}
