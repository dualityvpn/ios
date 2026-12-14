import Foundation
import CommonCrypto

enum DecryptorError: Error {
    case invalidParameters
    case keyDirivationFailed
    case decryptionFailed
    case decodingFailed
    case dataCorrupted
}

final class Decryptor {
    func decryptAES256CBCBase64(
        _ encryptedData: Data,
        password: String,
        saltbase64: String,
        ivBase64: String
    ) throws -> Data {
        // Convert salt and iv to Data
        guard let saltData = Data(base64Encoded: saltbase64),
              let ivData = Data(base64Encoded: ivBase64) else {
            throw DecryptorError.invalidParameters
        }

        guard let key = deriveKeyFromPassword(password: password, salt: saltData) else {
            throw DecryptorError.keyDirivationFailed
        }
        
        return try decryptAES256CBC(encryptedData, key: key, iv: ivData)
    }

    
    /// Decrypts AES-256 CBC encrypted data
    func decryptAES256CBC(_ encryptedData: Data, key: Data, iv: Data) throws -> Data {
        
        let bufferSize = encryptedData.count + kCCBlockSizeAES128
        var buffer = Data(count: bufferSize)
        var numBytesDecrypted: size_t = 0
        
        let status = key.withUnsafeBytes { keyBytes in
            iv.withUnsafeBytes { ivBytes in
                encryptedData.withUnsafeBytes { encryptedBytes in
                    buffer.withUnsafeMutableBytes { bufferBytes in
                        CCCrypt(
                            CCOperation(kCCDecrypt),
                            CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(kCCOptionPKCS7Padding),
                            keyBytes.baseAddress, key.count,
                            ivBytes.baseAddress,
                            encryptedBytes.baseAddress, encryptedData.count,
                            bufferBytes.baseAddress, bufferSize,
                            &numBytesDecrypted
                        )
                    }
                }
            }
        }
        
        
        
        guard status == kCCSuccess else { throw DecryptorError.decryptionFailed }
        
        return Data(buffer[..<numBytesDecrypted])
    }
    
    /// Generates a 32-byte AES key from a password using PBKDF2
    func deriveKeyFromPassword(password: String, salt: Data) -> Data? {
        let keyLength = 32 // AES-256 key size
        var derivedKey = Data(count: keyLength)
        
        let status = derivedKey.withUnsafeMutableBytes { derivedKeyBytes in
            salt.withUnsafeBytes { saltBytes in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    password, password.utf8.count,
                    saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self), salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                    10000, // Iterations
                    derivedKeyBytes.baseAddress?.assumingMemoryBound(to: UInt8.self), keyLength
                )
            }
        }
        
        return status == kCCSuccess ? derivedKey : nil
    }
}
