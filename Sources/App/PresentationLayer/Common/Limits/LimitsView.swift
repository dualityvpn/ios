import SwiftUI

struct LimitsView: View {
    
    @ObservedObject var viewModel: LimitsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                if let maxUsage = viewModel.limits.limits.maxUsage {
                    HStack(spacing: 0) {
                        OneText(text: Loc.Dashboard.Traffic.used + " ", style: .openSansSemiBold12)
                            .foregroundColor(Asset.TextColor.white.swiftUIColor)
                        OneText(text: viewModel.limits.limits.bytesToGBString(viewModel.limits.limits.currentUsage), style: .openSansSemiBold12)
                            .foregroundColor(viewModel.currentMBColor)
                        OneText(text: "/\(viewModel.limits.limits.bytesToGBString(maxUsage)) \(Loc.Common.gb)", style: .openSansSemiBold12)
                            .foregroundColor(Asset.TextColor.white.swiftUIColor)
                    }
                    Spacer()
                    viewModel.limits.limits.nextResetText.map {
                        OneText(text: $0, style: .captureRegular)
                            .foregroundColor(Asset.TextColor.white.swiftUIColor)
                    }
                } else {
                    OneText(text: "\(Loc.Dashboard.Traffic.used) \(viewModel.limits.limits.bytesToMBString(viewModel.limits.limits.currentUsage)) \(Loc.Common.mb)", style: .spaceMonoBold14)
                        .foregroundColor(Asset.TextColor.white.swiftUIColor)
                    Spacer()
                    OneText(text: "ထ", style: .captureRegular)
                        .foregroundColor(Asset.TextColor.textGray.swiftUIColor)
                        .padding(.trailing, 4)
                }
            }
            ProgressBarView(progress: viewModel.progress, colorProgressBar: viewModel.colorProgressBar)
        }
        .padding()
    }
    
}

extension Limits {
    
    func bytesToMBString(_ bytes: Int) -> String {
        let mbValue = Double(bytes) / 1024 / 1024
        return String(format: "%.0f", mbValue)
    }
    
    func bytesToGBString(_ bytes: Int) -> String {
        let mbValue = Double(bytes) / 1024 / 1024 / 1024
        return String(format: "%.1f", mbValue).replacingOccurrences(of: ".", with: ",")
    }
    

    var nextResetText: String? {
        nextReset
            .map(daysUntilReset(date:))
            .map {
                $0 == 0 ? Loc.Dashboard.Traffic.NextReset.today : "\(Loc.Dashboard.Traffic.nextReset) \($0) \(Loc.Dashboard.Traffic.NextReset.days)"
            }
    }
    
    var nextResetTextAlert: String? {
        nextReset
            .map(daysUntilReset(date:))
            .map {
            $0 == 0 ? "Next reset today or upgrade to premium plan" : "Next reset in \($0) or upgrade to premium plan"
        }
    }
    
    private var usagePercentage: Double? {
        guard let maxUsage else { return nil }
        guard maxUsage > 0 else { return 0 }
        return (Double(currentUsage) / Double(maxUsage)) * 100
    }
    
    private var progressImageName: String {
        let steppedPercentage = Int(round((usagePercentage ?? 100) / 10.0)) * 10
        let clamped = max(0, min(steppedPercentage, 100))
        return "Progress/Progress=\(clamped)%"
    }
}

private func daysUntilReset(date: Date) -> Int {
    let now = Date()
    let components = Calendar.current.dateComponents([.day], from: now, to: date)
    return components.day ?? 0
}

// MARK: - Preview
struct LimitsView_Previews: PreviewProvider {
    static var previews: some View {
        LimitsView(viewModel: LimitsViewModel(limits: .networkMock))
            .previewLayout(.sizeThatFits)
    }
}
