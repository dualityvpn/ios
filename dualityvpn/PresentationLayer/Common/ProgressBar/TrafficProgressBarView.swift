import SwiftUI

struct ProgressBarView: View {
    let progress: Double
    let colorProgressBar: Color
    
    var body: some View {
            GeometryReader { reader in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Asset.BackgroundColor.whitePrimary.swiftUIColor, lineWidth: 1)
                    if progress > 0.02 {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(colorProgressBar)
                            .frame(width: reader.size.width * progress, height: 9)
                    }
                }
                .frame(width: reader.size.width, height: 9)
            }
            .frame(height: 9)
        }
}

#Preview {
    ProgressBarView(progress: 0.021, colorProgressBar: .red)
        .background(.black)
}
