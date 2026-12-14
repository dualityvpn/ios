import Foundation
import Combine
import CoreLayer


public protocol AnyOptional {
    var isNil: Bool { get }
}

extension Optional: AnyOptional {
    public var isNil: Bool {
        switch self {
        case .none:
            return true
        case .some:
            return false
        }
    }
    
    var isNotNil: Bool {
        return !isNil
    }
}

@propertyWrapper
public struct UserDefault<T: Codable> {
    private let key: String
    private let defaultValue: T
    let groupUserDefaults: UserDefaults
    
    public init(_ key: String, defaultValue: T, suiteName: String) {
        self.key = key
        self.defaultValue = defaultValue
        self.groupUserDefaults = UserDefaults(suiteName: suiteName)!
    }
    
    public var wrappedValue: T {
        get {
            groupUserDefaults.oneValue(for: key) ?? defaultValue
        }
        set {
            groupUserDefaults.setOneValue(value: newValue, for: key)
        }
    }
}


extension UserDefaults {
    func oneValue<T: Codable>(for key: String) -> T? {
        guard let data = object(forKey: key) as? Data else {
            // Return defaultValue when no data in UserDefaults
            return nil
        }
        
        // Convert data to the desire data type
        let value = try? JSONDecoder().decode(T.self, from: data)
        return value
    }
    
    func setOneValue<T: Codable>(value: T?, for key: String) {
        if let optional = value as? AnyOptional, optional.isNil {
            removeObject(forKey: key)
        } else {
            // Convert newValue to data
            let data = try? JSONEncoder().encode(value)
            
            // Set value to UserDefaults
            set(data, forKey: key)
        }
    }
}
