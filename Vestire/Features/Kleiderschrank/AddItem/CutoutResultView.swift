import SwiftUI
import DesignSystem
import VestireCore

/// Step 3 · Result (Flow-13): compare original and cut-out.
struct CutoutResultView: View {
    let model: AddItemModel

    enum Version: Hashable { case original, cutout }
    @State private var version: Version = .cutout

    var body: some View {
        VStack(spacing: VSpacing.m) {
            Picker("Ansicht", selection: $version) {
                Text("Original").tag(Version.original)
                Text("Freigestellt").tag(Version.cutout)
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("Original oder freigestellt anzeigen")

            ZStack {
                VColor.card
                switch version {
                case .original:
                    if let original = model.original {
                        Image(uiImage: original)
                            .resizable()
                            .scaledToFit()
                            .accessibilityLabel("Originalfoto")
                    }
                case .cutout:
                    if let cutout = model.cutout {
                        Image(uiImage: cutout)
                            .resizable()
                            .scaledToFit()
                            .padding(VSpacing.l)
                            .accessibilityLabel("Freigestelltes Teil ohne Hintergrund")
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
                    .strokeBorder(VColor.border, lineWidth: 1)
            }
            .animation(.easeInOut(duration: 0.2), value: version)

            Text("Gut freigestellt? Dann weiter zu den Details.")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: VSpacing.s) {
                VButton("Weiter") { model.continueWithCutout() }
                    .accessibilityHint("Freigestelltes Bild verwenden und Details eingeben")
                VButton("Erneut fotografieren", kind: .secondary) { model.retake() }
            }
        }
        .padding(VSpacing.m)
        .onAppear {
            AccessibilityNotification.Announcement("Freigestellt").post()
        }
    }
}

#Preview("Light") {
    NavigationStack {
        CutoutResultView(model: .preview(.result))
            .background(VColor.background)
    }
}

#Preview("Dark") {
    NavigationStack {
        CutoutResultView(model: .preview(.result))
            .background(VColor.background)
    }
    .preferredColorScheme(.dark)
}
