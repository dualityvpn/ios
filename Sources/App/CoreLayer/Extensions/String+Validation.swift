import Foundation

extension String {
    var isEmail: Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPredicate.evaluate(with: normalizedEmail)
    }
    
    var normalizedEmail: String {
        trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
    
    var isNotEmpty: Bool { !isEmpty }
    
    
    var isValidIPv4: Bool {
        let parts = split(separator: ".")
        guard parts.count == 4 else { return false }
        
        for part in parts {
            guard let num = Int(part), num >= 0, num <= 255 else {
                return false
            }
            if part.hasPrefix("0") && part.count > 1 {
                return false
            }
        }
        
        return true
    }
    
    var asDouble: Double? {
        let filtered = self.filter { "0123456789.,".contains($0) }
        let standardized = filtered.replacingOccurrences(of: ",", with: ".")
        return Double(standardized)
    }
    
}
