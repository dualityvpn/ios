//
//  EnterCodeView.swift
//  DualityVPN
//

import SwiftUI

struct EnterCodeView: View {
    @StateObject var viewModel: EnterCodeViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            Spacer.fixedHeight(24)
            OneText(text: Loc.Code.description, style: .bodyRegular)
            Spacer.fixedHeight(16)
            OneField(viewModel: viewModel.codeViewModel, style: .dark)
            Spacer()
            OneButton(
                text: Loc.Code.redeem,
                isLoading: $viewModel.isLoading,
                disabled: viewModel.isRedeemDisabled,
                style: .black
            ) {
                DualityAppUtilites.endEditing()
                viewModel.didTapRedeem()
            }
#if os(macOS)
            .padding(.bottom)
#endif
        }
        .padding(.horizontal, 16)
        .navigationTitle(Loc.Code.title)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .alertView(
            isShowing: $viewModel.isShowingResult,
            title: viewModel.resultMessage,
            buttons: [
                .done { dismiss.callAsFunction() }
            ]
        )
    }
}

struct EnterCodeView_Previews: PreviewProvider {
    static var previews: some View {
        PresentationDI.shared.enterCodeView()
    }
}
