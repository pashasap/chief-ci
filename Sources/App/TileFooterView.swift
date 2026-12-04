import SwiftUI
import Core

/// The glass capsule look shared by every action pill on a tile: tinted fill, hairline border.
struct GlassPillStyle: ViewModifier {
    let tint: Color
    var horizontalPadding: CGFloat = 6

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, horizontalPadding)
            .background(tint.opacity(0.14), in: Capsule())
            .overlay(Capsule().strokeBorder(tint.opacity(0.28), lineWidth: 0.75))
    }
}

extension View {
    func glassPill(_ tint: Color, horizontalPadding: CGFloat = 6) -> some View {
        modifier(GlassPillStyle(tint: tint, horizontalPadding: horizontalPadding))
    }
}

/// Lays pills left to right at their natural width and wraps to a new row instead of shrinking.
struct PillFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(width: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(width: bounds.width, subviews: subviews)
        for (index, origin) in result.origins.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: .unspecified)
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            widest = max(widest, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: widest, height: y + rowHeight), origins)
    }
}

/// What sits on the tile below its own actions: Kit's pick mark and the row's control pills.
struct TileFooterView: View {
    let mark: PickMark?
    let controls: [InboxControl]
    let perform: (InboxControl) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let mark { pickMark(mark) }
            if !controls.isEmpty {
                PillFlowLayout(spacing: 8) {
                    ForEach(controls, id: \.action) { control in pill(control) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Kit's pick mark: the label, the catalog symbol and the token tint, all from Core.
    private func pickMark(_ mark: PickMark) -> some View {
        Label {
            Text(mark.label).font(.caption.weight(.semibold))
        } icon: {
            Image(systemName: mark.systemImage).font(.caption)
        }
        .foregroundStyle(Theme.color(mark.tint))
        .wrapping()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(mark.label)
    }

    private func pill(_ control: InboxControl) -> some View {
        let tint = tint(for: control.role)
        return Button { perform(control) } label: {
            Text(control.label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: control.minimumWidth, minHeight: max(44, control.minimumHeight))
                .glassPill(tint, horizontalPadding: 16)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!control.isEnabled)
        .accessibilityLabel(control.accessibilityLabel)
    }

    private func tint(for role: ControlRole) -> Color {
        switch role {
        case .primary: return Theme.accent
        case .destructive: return Theme.roseReject
        case .normal: return Theme.primaryWhite.opacity(0.84)
        }
    }
}
