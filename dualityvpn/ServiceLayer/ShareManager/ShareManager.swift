import Foundation

protocol ShareManagerProtocol {
    func generateFile(content: [String: Any]) -> URL?
}

final class ShareManager: ShareManagerProtocol {
    
    func generateFile(content: [String: Any]) -> URL? {
        
        return createAndShareFile(dictionary: content)
    }
    
    private func createAndShareFile(dictionary: [String: Any]) -> URL? {
        if let url = createFileWithDictionary(content: dictionary, fileName: "leafLogs.json") {
            return url
        } else {
            logNonFatal("failed create share file")
            print("Failed to create file.")
            return nil
        }
        
    }
    
    private func createFileWithDictionary(content: [String: Any], fileName: String) -> URL? {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(fileName)
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: content, options: .prettyPrinted)
            try jsonData.write(to: fileURL, options: .atomic)
            return fileURL
        } catch {
            logNonFatal("Error writing file", info: ["description":error.localizedDescription])
            print("Error writing file: \(error.localizedDescription)")
            return nil
        }
    }
}
