import SwiftUI

struct RoutingRuleView: View {
    
    enum TypeContent {
        case create, edit
    }
    
    @ObservedObject var ruleViewModel: RoutingRuleSettingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    let typeContent: TypeContent
    
    var body: some View {
        VStack(alignment: .leading) {
            switch typeContent {
            case .create:
                creationView()
            case .edit:
                editingView()
            }
        }
        .navigationTitle(Loc.CustomRouting.title)
        .padding(.horizontal, 16)
        .padding(.top, 20)
        .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
    }
}

extension RoutingRuleView {
    
    var firstStep: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                OneText(text: Loc.CustomRouting.FirstStep.title, style: .openSansSemiBold)
                    .foregroundStyle(Asset.TextColor.white.swiftUIColor)
                Spacer()
                Button {
                    withAnimation {
                        ruleViewModel.isFirstLaunch.toggle()
                    }
                } label: {
                    Image(asset: Asset.Images.closeIcon)
                        .renderingMode(.template)
                        .foregroundStyle(Asset.BackgroundColor.whitePrimary.swiftUIColor)
                }
                .frame(width: 24, height: 24)
                .macOSButtonModifier()
            }
            OneText(text: Loc.CustomRouting.FirstStep.description, style: .captureRegular)
                .foregroundStyle(Asset.TextColor.white.swiftUIColor)
        }
        .padding()
        .background(Asset.BackgroundColor.blackPrimary.swiftUIColor)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private func creationView() -> some View {
        Group {
            if ruleViewModel.isFirstLaunch {
                firstStep
            }
            RoutingRuleSettingsView(viewModel: ruleViewModel)
            Spacer()
            OneButton(text: Loc.CustomRouting.CreateButton.title, disabled: !ruleViewModel.isSavable, style: .black) {
                ServicesDI.shared.routingRepository.addUserRouting(ruleViewModel.routing)
                dismiss()
            }
#if os(macOS)
.padding(.bottom)
#endif
        }
    }
    
    private func editingView() -> some View {
        Group {
            RoutingRuleSettingsView(viewModel: ruleViewModel)
            Spacer()
            OneButton(text: Loc.CustomRouting.SaveButton.title, disabled: !ruleViewModel.isSavable, style: .black) {
                ServicesDI.shared.routingRepository.updateUserRouting(ruleViewModel.routing)
                dismiss()
            }
#if os(macOS)
.padding(.bottom)
#endif
        }
    }
}
