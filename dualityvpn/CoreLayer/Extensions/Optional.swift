import Foundation

public extension Optional {
    var isEmpty: Bool {
        return self == nil
    }
    
    var isNotEmpty: Bool {
        return !isEmpty
    }
}
