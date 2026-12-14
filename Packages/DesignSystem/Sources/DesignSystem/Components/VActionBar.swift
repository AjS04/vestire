import SwiftUI

/// Sticky bottom action area (docs/design-specs.md §1): padding 12 top / 24 sides / 8 bottom,
/// gap 8, `surface/background`. Stacked by default; `.horizontal` puts two buttons side by side
/// with equal width (Secondary left, Primary right); at accessibility text sizes they stack too.
public struct VActionBar<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let axis: Axis
    private let content: Content

    public init(_ axis: Axis = .vertical, @ViewBuilder content: () -> Content) {
        self.axis = axis
        self.content = content()
    }

    public var body: some View {
        Group {
            if axis == .horizontal && !dynamicTypeSize.isAccessibilitySize {
                HStack(spacing: VSpacing.s) { content }
            } else {
                VStack(spacing: VSpacing.s) { content }
            }
        }
        .padding(.top, VSpacing.sm)
        .padding(.horizontal, VSpacing.page)
        .padding(.bottom, VSpacing.s)
        .frame(maxWidth: .infinity)
        .background(VColor.background)
        .accessibilityElement(children: .contain)
        // Lets the accessibility audit see which content is behind the bar.
        .accessibilityIdentifier("VActionBar")
    }
}

extension View {
    /// Pins a `VActionBar` above the home indicator / tab bar; content scrolls behind it.
    public func vActionBar<Content: View>(_ axis: Axis = .vertical, @ViewBuilder content: () -> Content) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            VActionBar(axis, content: content)
        }
    }
}

private struct VActionBarGallery: View {
    var body: some View {
        ScrollView {
            Text("Inhalt").frame(maxWidth: .infinity, minHeight: 400).background(VColor.card)
        }
        .background(VColor.background)
        .vActionBar(.horizontal) {
            VButton("Anderes Outfit", kind: .secondary) {}
            VButton("Anziehen") {}
        }
    }
}

#Preview("Light") { VActionBarGallery() }
#Preview("Dark") { VActionBarGallery().preferredColorScheme(.dark) }
