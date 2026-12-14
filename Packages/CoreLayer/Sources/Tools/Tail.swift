import Foundation

public func tail(of url: URL, lines count: Int) throws -> String {
    guard count > 0 else { return "" }
    
    // Read the file contents into a string
    let fileContents = try String(contentsOf: url, encoding: .utf8)
    
    // Split the content by new lines
    let allLines = fileContents.components(separatedBy: .newlines)
    
    // Get the last `count` lines
    let tailLines = allLines.suffix(count)
    
    // Join the lines back into a single string with newline separators
    return tailLines.joined(separator: "\n")
}
