import Foundation
import KeychainSwift

enum KeychainError: Error {
    case empty
}

protocol KeychainWrapperProtocol: AnyObject {
    func getValue<T: Codable>(for key: String) throws -> T
    func setValue<T: Codable>(value: T?, for key: String) throws
}
final class KeychainWrapper: KeychainWrapperProtocol {
    fileprivate let keychain = KeychainSwift()
    private let jsonDecoder = JSONDecoder()
    private let jsonEncoder = JSONEncoder()
    
    func getValue<T: Codable>(for key: String) throws -> T {
        guard let data = keychain.getData(key) else {
            throw KeychainError.empty
        }
        
        return try jsonDecoder.decode(T.self, from: data)
    }
    
    func setValue<T: Codable>(value: T?, for key: String) throws {
        guard value != nil else {
            keychain.delete(key)
            return
        }
        let data = try jsonEncoder.encode(value)
        keychain.set(data, forKey: key)
    }
}

extension KeychainWrapperProtocol {
    func deleteValue(for key: String) throws {
        try setValue(value: Optional<EmptyRequest>(nil), for: key)
    }
}

extension KeychainWrapperProtocol {
    var jwtModel: JWTResponseModel? {
        get { try? getValue(for: KeychainNetworkConstants.userDataKey) }
        set { try? setValue(value: newValue, for: KeychainNetworkConstants.userDataKey) }
    }
    
    var credentials: Credentials? {
        get { try? getValue(for: KeychainNetworkConstants.userBiometricDataKey) }
        set { try? setValue(value: newValue, for: KeychainNetworkConstants.userBiometricDataKey) }
    }
}
