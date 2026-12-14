import SwiftUI
import StoreKit
import SubscriptionService

enum SubscriptionSegment: CaseIterable, Identifiable {
    case monthly, yearly
    
    var id: Self { self }
    
    var text: String {
        switch self {
        case .monthly:
            return Loc.Subscriptions.Segment.monthly
        case .yearly:
            return Loc.Subscriptions.Segment.yearly
        }
    }
}

struct SubscriptionsView: View {
    @ObservedObject var viewModel: SubscriptionViewModel
    @State var selectedSegment: SubscriptionSegment = .monthly
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        content
            .background(Asset.BackgroundColor.backgroundPrimary.swiftUIColor)
            .navigationTitle(Loc.Subscriptions.title)
            .alertView(
                isShowing: $viewModel.isShowSuccessRestorePurchases,
                title: Loc.Account.RestoreAlert.title,
                buttons: [
                    .init(title: Loc.Common.done, style: .primary, onTap: {})
                ]
            )
    }
    
    var content: some View {
        VStack(spacing: 0) {
            subscription
            Spacer()
            if let renewalTerms = viewModel.renewalTerms() {
                OneText(text: renewalTerms, style: .captureRegular)
                    .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            OneButton(text: Loc.Subscriptions.Button.title, disabled: viewModel.selectedPackage.isNil,  style: .black, onTap: {
                viewModel.buySubscription(successfulAction: {
                    self.dismiss()
                })
            })
#if os(iOS)
            .padding(EdgeInsets(top: 8, leading: 16, bottom: 0, trailing: 16))
#else
            .padding(EdgeInsets(top: 8, leading: 16, bottom: 16, trailing: 16))
#endif
        }
        .onChange(of: selectedSegment) { newValue in
            viewModel.clearSelectedPackage()
        }
    }
}

extension SubscriptionsView {
    
    @ViewBuilder
    private func section<Content: View>(
        title: String,
        description: String?,
        content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                OneText(text: title, style: .section)
                if let description {
                    OneText(text: description, style: .captureRegular)
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal)
            .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
            content()
        }
    }
    
    private var productsLoadFailed: some View {
        VStack(alignment: .leading, spacing: 8) {
            OneText(text: Loc.Subscription.errorProductFetchFailed, style: .captureRegular)
                .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
            OneButton(text: Loc.Common.update, style: .mediumBlue) {
                viewModel.loadProducts()
            }
        }
    }
    
    private var subscription: some View {
        section(
            title: Loc.Subscriptions.Subscriptions.title,
            description: nil
        ) {
            VStack(spacing: 0) {
                PillSegmentedPicker(selection: $selectedSegment, options: SubscriptionSegment.allCases) { option in
                    option.text
                }
                .padding(EdgeInsets(top: 8, leading: 16, bottom: 16, trailing: 16))
                ScrollView(.horizontal) {
                    switch selectedSegment {
                    case .monthly:
                        segmentButtons(type: .monthly)
                    case .yearly:
                        segmentButtons(type: .yearly)
                    }
                }
                .frame(maxHeight: 300)
                .scrollIndicators(.hidden)
            }
        }
    }
    
    private func segmentButtons(type: SubscriptionSegment) -> some View {
        switch type {
            case .monthly:
                return HStack {
                    Spacer.fixedWidth(16)
                    if let monthBasic = viewModel.productPrice(for: .basicMonthly),
                       let monthPremium = viewModel.productPrice(for: .premiumMonthly) {
                        PriceButton(
                            title: Loc.Account.Subscription.SubscriptionType.basic,
                            description: Loc.Subscriptions.Monthly.label,
                            price: monthBasic.formatted,
                            type: .basic(package: Loc.Subscriptions.Package.unlimited),
                            size: .medium,
                            isSelected: viewModel.isSelectedButton(package: .basicMonthly)
                        ) {
                            viewModel.setPackage(package: .basicMonthly)
                        }
                        
                        PriceButton(
                            title: Loc.Common.premium,
                            description: Loc.Subscriptions.Monthly.label,
                            price: monthPremium.formatted,
                            type: .premium(package: Loc.Subscriptions.Package.unlimited),
                            size: .medium,
                            isSelected: viewModel.isSelectedButton(package: .premiumMonthly)
                        ) {
                            viewModel.setPackage(package: .premiumMonthly)
                        }
                    } else if viewModel.isLoadingProducts {
                        PriceButton(isLoading: true, size: .medium)
                        PriceButton(isLoading: true, size: .medium)
                    } else {
                        productsLoadFailed
                    }
                    Spacer.fixedWidth(16)
                }
            case .yearly:
                return HStack {
                    Spacer.fixedWidth(16)
                    if let yearBasic = viewModel.productPrice(for: .basicYearly),
                       let yearPremium = viewModel.productPrice(for: .premiumYearly) {
                        PriceButton(
                            title: Loc.Account.Subscription.SubscriptionType.basic,
                            description: Loc.Subscriptions.Yearly.label,
                            price: yearBasic.formatted,
                            type: .basic(package: Loc.Subscriptions.Package.unlimited),
                            size: .medium,
                            isSelected: viewModel.isSelectedButton(package: .basicYearly)
                        ) {
                            viewModel.setPackage(package: .basicYearly)
                        }
                        PriceButton(
                            title: Loc.Common.premium,
                            description: Loc.Subscriptions.Yearly.label,
                            price: yearPremium.formatted,
                            type: .premium(package: Loc.Subscriptions.Package.unlimited),
                            size: .medium,
                            isSelected: viewModel.isSelectedButton(package: .premiumYearly)
                        ) {
                            viewModel.setPackage(package: .premiumYearly)
                        }
                    } else if viewModel.isLoadingProducts {
                        PriceButton(isLoading: true, size: .medium)
                        PriceButton(isLoading: true, size: .medium)
                    } else {
                        productsLoadFailed
                    }
                    Spacer.fixedWidth(16)
                }
        }
    }
}

func yearlySavings(monthlyPriceString: Decimal, yearlyPriceString: Decimal) -> (amount: Decimal, percent: Decimal)? {
    let fullYearPrice = monthlyPriceString * 12
    let savings = fullYearPrice - yearlyPriceString
    let percent = (savings / fullYearPrice) * 100
    return (amount: savings, percent: percent)
}

func yearlyToMonth(yearlyPriceString: Decimal) -> Decimal {
    return yearlyPriceString / 12
}


