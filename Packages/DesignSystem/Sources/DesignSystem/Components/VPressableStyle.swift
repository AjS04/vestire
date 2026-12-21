import SwiftUI

/// Pressed state for tappable cards and tiles (#116): slightly smaller and lighter while the finger is down.
/// With "Bewegung reduzieren" only the opacity changes, without animation.
/// Buttons, list rows and icon buttons keep their own styles (`VButtonStyle`, `VListRow`, `VIconButton`).
public struct VPressableStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        VPressableBody(configuration: configuration)
    }
}

private struct VPressableBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let isPressed = configuration.isPressed && isEnabled
        configuration.label
            .scaleEffect(isPressed && !reduceMotion ? 0.97 : 1)
            .opacity(isPressed ? 0.8 : 1)
            .vAnimation(.easeOut(duration: 0.15), value: isPressed)
    }
}

extension ButtonStyle where Self == VPressableStyle {
    /// See `VPressableStyle`.
    public static var vPressable: VPressableStyle { VPressableStyle() }
}

private struct VPressableGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            Button {} label: {
                VCard { Text("Karte antippen und halten").vFont(VFont.cardTitle).foregroundStyle(VColor.textPrimary) }
            }
            .buttonStyle(.vPressable)
            Button {} label: {
                RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
                    .fill(VColor.brandSubtle)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(width: 160)
            }
            .buttonStyle(.vPressable)
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VPressableGallery() }
#Preview("Dark") { VPressableGallery().preferredColorScheme(.dark) }
