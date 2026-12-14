//
//  QRCodeBottomSheet.swift
//  DualityVPN
//
//  Created on 2025-10-17.
//

import SwiftUI

struct QRCodeBottomSheet: View {
    let url: String
    let userID: String
    @Environment(\.dismiss) private var dismiss

    private let qrGenerator = QRCodeGenerator()

    var body: some View {
        #if os(iOS)
        iOSContent
        #else
        macOSContent
        #endif
    }

    // MARK: - iOS Layout

    private var iOSContent: some View {
        VStack(spacing: 24) {
            // Drag indicator
            Capsule()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 8)

            // Title
            VStack(spacing: 8) {
                OneText(text: Loc.Referral.Qr.title, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)

                OneText(text: Loc.Referral.Qr.description, style: .bodyRegular)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
            }

            // QR Code
            qrCodeView
                .padding(.vertical, 16)

            // Referral Link
            VStack(spacing: 8) {
                OneText(text: Loc.Referral.Qr.referralLink, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)

                HStack {
                    OneText(text: url, style: .bodyRegular)
                        .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    Button {
                        copyToClipboard(url)
                        PresentationDI.shared.toastHandler.showAlert(text: Loc.Referral.Qr.linkCopied)
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .foregroundStyle(Asset.TextColor.titleBlue.swiftUIColor)
                    }
                }
                .padding()
                .background(Asset.BackgroundColor.glassDark.swiftUIColor.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Action button
            OneButton(text: Loc.Referral.Qr.share, image: Asset.Images.shareIcon.swiftUIImage, style: .white) {
                shareQRCode()
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Asset.BackgroundColor.blackPrimary.swiftUIColor)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - macOS Layout

    private var macOSContent: some View {
        VStack(spacing: 24) {
            // Title
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    OneText(text: Loc.Referral.Qr.title, style: .openSansSemiBold)
                        .foregroundStyle(Asset.TextColor.white.swiftUIColor)

                    OneText(text: Loc.Referral.Qr.description, style: .bodyRegular)
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                }
                Spacer()

                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                }
                .buttonStyle(.plain)
            }

            // QR Code
            qrCodeView
                .padding(.vertical, 16)

            // Referral Link
            VStack(spacing: 8) {
                OneText(text: Loc.Referral.Qr.referralLink, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)

                HStack {
                    OneText(text: url, style: .bodyRegular)
                        .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    Button {
                        copyToClipboard(url)
                        PresentationDI.shared.toastHandler.showAlert(text: Loc.Referral.Qr.linkCopied)
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .foregroundStyle(Asset.TextColor.titleBlue.swiftUIColor)
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                .background(Asset.BackgroundColor.glassDark.swiftUIColor.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(24)
        .frame(width: 400)
        .background(Asset.BackgroundColor.blackPrimary.swiftUIColor)
    }

    // MARK: - QR Code View

    private var qrCodeView: some View {
        Group {
            if let qrImage = qrGenerator.generateQRCode(from: url, size: 250) {
                qrImage
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 250, height: 250)
                    .overlay {
                        OneText(text: Loc.Referral.Qr.unavailable, style: .bodyRegular)
                            .foregroundStyle(Asset.TextColor.grayNew.swiftUIColor)
                    }
            }
        }
    }

    // MARK: - Actions

    private func copyToClipboard(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #else
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        #endif
    }

    private func shareQRCode() {
        guard let qrImage = qrGenerator.generateHighResQRCode(from: url) else {
            PresentationDI.shared.toastHandler.showAlert(text: Loc.Referral.Qr.generationFailed)
            return
        }

        #if os(iOS)
        let activityVC = UIActivityViewController(
            activityItems: [qrImage, url],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
        #else
        let sharingService = NSSharingService(named: .sendViaAirDrop)
        sharingService?.perform(withItems: [qrImage, url as NSString])
        #endif
    }
}

#Preview {
    QRCodeBottomSheet(
        url: "https://invite.example.com/test?referral_code=user123",
        userID: "user123"
    )
}
