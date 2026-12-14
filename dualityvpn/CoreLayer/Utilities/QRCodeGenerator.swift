//
//  QRCodeGenerator.swift
//  DualityVPN
//
//  Created on 2025-10-17.
//

import Foundation
import SwiftUI
import CoreImage.CIFilterBuiltins

struct QRCodeGenerator {
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()

    /// Generates a QR code image from a string
    /// - Parameters:
    ///   - string: The string to encode in the QR code
    ///   - size: The size of the output image (default: 200x200)
    /// - Returns: A SwiftUI Image containing the QR code, or nil if generation fails
    func generateQRCode(from string: String, size: CGFloat = 200) -> Image? {
        guard let data = string.data(using: .utf8) else {
            return nil
        }

        filter.message = data
        filter.correctionLevel = "M" // Medium error correction

        guard let outputImage = filter.outputImage else {
            return nil
        }

        // Scale the QR code to the desired size
        let scale = size / outputImage.extent.width
        let scaledImage = outputImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))

        #if os(iOS)
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }
        let uiImage = UIImage(cgImage: cgImage)
        return Image(uiImage: uiImage)
        #else
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }
        let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: size, height: size))
        return Image(nsImage: nsImage)
        #endif
    }

    /// Generates a high-resolution QR code for sharing/saving
    /// - Parameter string: The string to encode
    /// - Returns: Platform-specific image (UIImage on iOS, NSImage on macOS)
    func generateHighResQRCode(from string: String) -> PlatformImage? {
        guard let data = string.data(using: .utf8) else {
            return nil
        }

        filter.message = data
        filter.correctionLevel = "H" // High error correction

        guard let outputImage = filter.outputImage else {
            return nil
        }

        // Generate high-res QR code (1024x1024)
        let scale: CGFloat = 1024 / outputImage.extent.width
        let scaledImage = outputImage.transformed(by: CGAffineTransform(scaleX: scale, y: scale))

        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }

        #if os(iOS)
        return UIImage(cgImage: cgImage)
        #else
        return NSImage(cgImage: cgImage, size: NSSize(width: 1024, height: 1024))
        #endif
    }
}

// Platform-specific image type alias
#if os(iOS)
typealias PlatformImage = UIImage
#else
typealias PlatformImage = NSImage
#endif
