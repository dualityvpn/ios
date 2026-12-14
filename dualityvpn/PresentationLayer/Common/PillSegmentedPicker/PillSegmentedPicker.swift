import SwiftUI

public struct PillSegmentedPicker<Option: Hashable>: View {
    @Binding private var selection: Option
    private let options: [Option]
    private let label: (Option) -> String

    public var height: CGFloat = 50
    public var contentPadding: CGFloat = 5
    public var backgroundColor: Color = Asset.BackgroundColor.grayLight.swiftUIColor
    public var indicatorColor: Color = Asset.BackgroundColor.whitePrimary.swiftUIColor
    public var selectedTextColor: Color = .primary
    public var deselectedTextColor: Color = .secondary
    public var font: Font? = OneStyle.openSansSemiBold12.font

    @Environment(\.colorScheme) private var scheme

    public init(
        selection: Binding<Option>,
        options: [Option],
        label: @escaping (Option) -> String
    ) {
        self._selection = selection
        self.options = options
        self.label = label
    }

    public var body: some View {
        GeometryReader { proxy in
            let layout = Layout(
                containerWidth: proxy.size.width,
                height: height,
                contentPadding: contentPadding,
                count: options.count
            )

            ZStack(alignment: .leading) {
                backgroundPill(layout: layout)
                selectedIndicator(layout: layout)
                labelsRow(layout: layout)
            }
            .frame(height: layout.height)
        }
        .frame(height: height)
    }
}

private extension PillSegmentedPicker {
    func backgroundPill(layout: Layout) -> some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(backgroundColor)
    }

    func selectedIndicator(layout: Layout) -> some View {
        guard let idx = options.firstIndex(of: selection) else { return AnyView(EmptyView()) }

        return AnyView(
            RoundedRectangle(cornerRadius: 14)
                .fill(indicatorColor)
                .frame(width: layout.indicatorWidth, height: layout.indicatorHeight)
                .padding(.horizontal, layout.indicatorEdgeInset)
                .offset(x: layout.contentPadding + CGFloat(idx) * layout.segmentWidth)
                .animation(.spring(response: 0.25, dampingFraction: 0.9), value: selection)
                .accessibilityHidden(true)
        )
    }

    func labelsRow(layout: Layout) -> some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { i in
                let option = options[i]
                segmentButton(option: option)
            }
        }
        .padding(layout.contentPadding)
    }

    func segmentButton(option: Option) -> some View {
        Button {
            guard selection != option else { return }
            selection = option
        } label: {
            Text(label(option))
                .font(font)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .foregroundStyle(Asset.TextColor.textPrimary.swiftUIColor)
        .macOSButtonModifier()
    }
}

private extension PillSegmentedPicker {
    struct Layout {
        let containerWidth: CGFloat
        let height: CGFloat
        let contentPadding: CGFloat
        let count: Int

        let indicatorEdgeInset: CGFloat = 2
        let indicatorVerticalInset: CGFloat = 4

        var contentWidth: CGFloat {
            max(0, containerWidth - contentPadding * 2)
        }

        var segmentWidth: CGFloat {
            guard count > 0 else { return contentWidth }
            return contentWidth / CGFloat(count)
        }

        var indicatorWidth: CGFloat {
            segmentWidth - indicatorEdgeInset * 2
        }

        var indicatorHeight: CGFloat = 40
    }
}
