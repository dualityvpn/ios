import SwiftUI

struct ToastErrorView: View {
    let toast: Toast
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .top) {
                    OneText(text: toast.message, style: .openSansSemiBold)
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let description = toast.description {
                    OneText(text: description, style: .captureRegular)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundColor(Asset.TextColor.textGray.swiftUIColor)
                }
            }
            Spacer()
            if let accessoryView = toast.accessory {
                accessoryView.view()
                    .padding(.leading, 8)
            }
            
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 80)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .foregroundColor(Asset.BackgroundColor.gray2.swiftUIColor)
        }
        .contentShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityIdentifier("toast_content_\(toast.id)")
    }
}

#Preview {
    ToastErrorView(toast: Toast(message: "ICP ERROR"))
    ToastErrorView(toast: Toast.trafficToast(limits: NetworkLimits(limits: .init(currentUsage: 100, maxUsage: 10000, nextReset: Date(timeIntervalSinceNow: 60*60*24*2)), isOnline: true, isSuspended: false), onTap: { }))
    ToastErrorView(toast: Toast.trafficToast(limits: NetworkLimits(limits: .init(currentUsage: 100, maxUsage: 10000, nextReset: Date(timeIntervalSinceNow: 60*60*24*2)), isOnline: true, isSuspended: false), onTap: { })).padding(.horizontal, 90)
}


