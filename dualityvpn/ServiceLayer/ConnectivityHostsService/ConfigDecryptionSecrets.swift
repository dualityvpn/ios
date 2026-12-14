//
//  ConfigDecryptionSecrets.swift
//  dualityvpn
//

import Foundation

/// Password, salt and IV that decrypt the remote list of backend hosts.
struct ConfigDecryptionSecrets: Equatable {
    let password: String
    let saltBase64: String
    let ivBase64: String

    init(file: EnvironmentFile) throws {
        password = try file.text(.encryptionPassword)
        saltBase64 = try file.text(.encryptionSalt)
        ivBase64 = try file.text(.encryptionIV)
    }
}
