import AppKit

extension NSImage {
    func tinted(with color: NSColor) -> NSImage {
        let newImage = self.copy() as! NSImage
        newImage.lockFocus()
        color.set()
        let rect = NSRect(origin: .zero, size: newImage.size)
        rect.fill(using: .sourceAtop)
        newImage.unlockFocus()
        return newImage
    }
}
