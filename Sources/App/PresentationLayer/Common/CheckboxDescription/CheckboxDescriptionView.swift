import SwiftUI

final class CheckboxDescriptionViewModel: ObservableObject {
    
    enum Style {
        case light, dark
    }
    
    @Published var isChecked: Bool = false
    @Published var isError: Bool = false
    @Published var header: String?
    @Published var text: String
    @Published var linkText: String?
    @Published var linkURL: URL?
    var style: Style
    
    init(isChecked: Bool = false, header: String? = nil, text: String, linkText: String? = nil, linkURL: URL? = nil, style: Style = .light) {
        self.isChecked = isChecked
        self.header = header
        self.text = text
        self.linkText = linkText
        self.linkURL = linkURL
        self.style = style
    }
    
    func buildAttributedString(fullText: String, linkText: String?) -> AttributedString {
            var attributedString = AttributedString(fullText)
            
            if let linkText = linkText,
               let range = fullText.range(of: linkText),
               let attributedRange = Range(range, in: attributedString) {
                attributedString[attributedRange].foregroundColor = .white
                attributedString[attributedRange].underlineStyle = .single
            }
            
            return attributedString
        }
}

struct CheckboxDescriptionView: View {
    @ObservedObject var viewModel: CheckboxDescriptionViewModel
    @State private var showWebView: Bool = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Button {
                viewModel.isChecked.toggle()
                viewModel.isError = false
            } label: {
                ZStack(alignment: .center) {
                    Rectangle()
                        .fill(Asset.BackgroundColor.whitePrimary.swiftUIColor)
                        .frame(width: 16, height: 16)
                        .cornerRadius(4)
                    Image(asset: Asset.Images.checkIcon)
                        .renderingMode(.template)
                        .opacity(viewModel.isChecked ? 1 : 0)
                        .foregroundStyle(viewModel.style == .light ? Asset.BackgroundColor.whitePrimary.swiftUIColor : Asset.BackgroundColor.blackPrimary.swiftUIColor)
                }.frame(width: 16, height: 16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Asset.BackgroundColor.gray3.swiftUIColor, lineWidth: 1)
                    )
            }
            .macOSButtonModifier()
            
            VStack(alignment: .leading, spacing: 4) {
                if let header = viewModel.header {
                    OneText(text: header, style: .captureRegular)
                        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                }
                Text(viewModel.buildAttributedString(fullText: viewModel.text, linkText: viewModel.linkText))
                    .font(OneStyle.captureRegular.font)
                    .foregroundColor(viewModel.isError ? Asset.TextColor.red.swiftUIColor : Asset.TextColor.grayNew.swiftUIColor)
                    .lineLimit(5)
                    .onTapGesture {
                        if viewModel.linkURL != nil {
                            showWebView = true
                        }
                    }
            }
        }
#if os(macOS)
        .popover(isPresented: $showWebView, arrowEdge: .trailing) {
            if let url = viewModel.linkURL {
                WebView(url: url)
                    .frame(width: 300, height: 400)
            }
        }
#elseif os(iOS)
        .sheet(isPresented: $showWebView) {
            if let url = viewModel.linkURL {
                WebView(url: url)
            }
        }
#endif
    }

}
struct CheckboxDescriptionView_Previews: PreviewProvider {
    static var tocViewModel = CheckboxDescriptionViewModel(text: Loc.SignUp.Registration.toC(Loc.Settings.termsOfService))
    static var privacyPolicyViewModel = CheckboxDescriptionViewModel(text: Loc.SignUp.Registration.privacyPolicy)
    
    static var previews: some View {
        VStack(spacing: 12) {
            CheckboxDescriptionView(viewModel: tocViewModel)
            CheckboxDescriptionView(viewModel: privacyPolicyViewModel)
        }.padding(.horizontal, 16)
    }
}
