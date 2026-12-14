import AVFoundation
import PhotosUI
import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Flow-04 · Selfie (A-02): live front camera with a face guide, or a picture from the library.
/// Only reachable after the consent sheet; the system prompt for the camera appears here.
struct SelfieView: View {
    /// Why the last selfie gave no result.
    let failure: ColorAnalysisFailure?
    /// Picture data and the aspect ratio of the preview (`nil` for library pictures).
    let onSelfie: (Data, Double?) async -> Void
    let onCaptureFailed: () -> Void
    let onDenied: () -> Void
    let onQuestionnaire: () -> Void

    @State private var camera = SelfieCamera()
    @State private var isRunning = false
    @State private var isBusy = false
    @State private var showsLibrary = false
    @State private var librarySelection: PhotosPickerItem?
    @Environment(\.scenePhase) private var scenePhase

    private static let aspectRatio = 354.0 / 342.0

    var body: some View {
        OnboardingScreen(topTrigger: failure) {
            OnboardingTitle(title: "Du im besten Licht.", intro: "Halte dein Gesicht mittig im Rahmen.")
            if let failure {
                VHintCard(failure.hint, systemImage: failure == .tooDark || failure == .tooBright ? "sun.max" : "info.circle")
            }
            viewfinder
            hints
            if failure != nil {
                // A way on when the selfie keeps failing.
                Button("Lieber drei Fragen beantworten", action: onQuestionnaire)
                    .buttonStyle(.plain)
                    .vFont(VFont.rowTitle)
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(minHeight: VSize.minTouchTarget)
            }
            VPrivacyLine("Deine Selfies bleiben auf deinem iPhone. Die Farbanalyse erfolgt direkt auf deinem Gerät.")
            #if DEBUG
            TestPortraitMenu { data in use(data, aspectRatio: nil) }
            #endif
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { controls }
        .task { await startCamera() }
        .onDisappear {
            camera.stop()
            isRunning = false
        }
        .photosPicker(isPresented: $showsLibrary, selection: $librarySelection, matching: .images)
        .onChange(of: librarySelection) { _, item in
            guard let item else { return }
            librarySelection = nil
            Task {
                guard let data = try? await item.loadTransferable(type: Data.self) else { return onCaptureFailed() }
                use(data, aspectRatio: nil)
            }
        }
        .onChange(of: failure, initial: true) { _, failure in
            if let failure { AccessibilityNotification.Announcement(failure.hint).post() }
        }
    }

    // MARK: - Viewfinder

    private var viewfinder: some View {
        ZStack {
            if isRunning, scenePhase == .active {
                CameraPreview(session: camera.session)
            } else {
                PortraitIllustration(drape: ColorType.fruehling.palette[1])
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .overlay {
            GeometryReader { proxy in
                Ellipse()
                    .strokeBorder(VColor.card, lineWidth: 2)
                    .frame(width: proxy.size.width * 216 / 354, height: proxy.size.height * 270 / 342)
                    .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
            // The guide lies on a photo, so it stays light in dark mode.
            .environment(\.colorScheme, .light)
        }
        .overlay(alignment: .bottomLeading) {
            if !isRunning {
                Text("Beispielvorschau · Kamera noch nicht aktiv")
                    .vFont(VFont.caption.limited(to: 22))
                    .foregroundStyle(VColor.textPrimary)
                    .padding(VSpacing.s)
                    .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                    .padding(VSpacing.sm)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isRunning ? "Kameravorschau mit Rahmen für dein Gesicht" : "Beispielvorschau. Kamera noch nicht aktiv.")
    }

    private var hints: some View {
        HStack(alignment: .top, spacing: VSpacing.m) {
            hint("Tageslicht", systemImage: "sun.max")
            hint("Ohne Make-up", systemImage: "face.smiling")
            hint("Ohne Filter", systemImage: "sparkles")
        }
    }

    private func hint(_ text: String, systemImage: String) -> some View {
        VStack(spacing: VSpacing.s) {
            Image(systemName: systemImage)
                .font(.system(size: 22))
                .frame(height: 24)
                .accessibilityHidden(true)
            Text(text)
                .vFont(VFont.caption.limited(to: 20))
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(VColor.textPrimary)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Controls

    private var controls: some View {
        HStack {
            Button { showsLibrary = true } label: { controlIcon("photo") }
            .disabled(isBusy)
            .accessibilityLabel("Selfie aus der Mediathek wählen")
            Spacer()
            shutter
            Spacer()
            if SelfieCamera.canSwitch {
                Button { switchCamera() } label: { controlIcon("arrow.triangle.2.circlepath.camera") }
                    .disabled(!isRunning || isBusy)
                    .accessibilityLabel("Kamera wechseln")
            } else {
                // Keeps the shutter in the middle.
                Color.clear.frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, VSpacing.page - VSpacing.s)
        .padding(.vertical, VSpacing.sm)
        .frame(maxWidth: .infinity)
        .background(VColor.background)
    }

    private func controlIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 22))
            .foregroundStyle(VColor.textPrimary)
            .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
            .contentShape(Rectangle())
    }

    private var shutter: some View {
        Button(action: capture) {
            Circle()
                .fill(isRunning ? VColor.actionPrimary : VColor.track)
                .frame(width: 60, height: 60)
                .frame(width: 72, height: 72)
                .overlay { Circle().strokeBorder(isRunning ? VColor.actionPrimary : VColor.controlBorder, lineWidth: 3) }
                .contentShape(Circle())
        }
        .disabled(!isRunning || isBusy)
        .accessibilityLabel("Selfie aufnehmen")
    }

    // MARK: - Actions

    private func startCamera() async {
        switch SelfieCamera.permission {
        case .denied:
            return onDenied()
        case .notDetermined:
            guard await SelfieCamera.requestPermission() else { return onDenied() }
        case .allowed:
            break
        }
        guard !Task.isCancelled else { return }
        // Without a camera (Simulator) the example stays; the library still works.
        guard (try? await camera.start()) != nil else { return }
        if Task.isCancelled { camera.stop() } else { isRunning = true }
    }

    private func capture() {
        isBusy = true
        Task {
            do {
                await onSelfie(try await camera.capture(), Self.aspectRatio)
            } catch {
                onCaptureFailed()
            }
            isBusy = false
        }
    }

    private func use(_ data: Data, aspectRatio: Double?) {
        isBusy = true
        Task {
            await onSelfie(data, aspectRatio)
            isBusy = false
        }
    }

    private func switchCamera() {
        isBusy = true
        Task {
            try? await camera.switchCamera()
            isBusy = false
        }
    }
}

/// `AVCaptureVideoPreviewLayer`; the front camera is mirrored automatically.
private struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
    }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer?.session = session
        view.previewLayer?.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}
}

#if DEBUG
/// DEBUG: drawn faces (nobody real) that go through the real analysis, e.g. in the Simulator.
/// Release excludes both this menu and the files (`EXCLUDED_SOURCE_FILE_NAMES` in project.yml).
private struct TestPortraitMenu: View {
    let onSelect: (Data) -> Void

    private let samples = [
        ("Warm", "sample-portrait-warm"), ("Kühl", "sample-portrait-cool"), ("Zu dunkel", "sample-portrait-dark"),
    ]

    var body: some View {
        Menu {
            ForEach(samples, id: \.1) { title, name in
                Button(title) {
                    guard let url = Bundle.main.url(forResource: name, withExtension: "jpg"),
                          let data = try? Data(contentsOf: url)
                    else { return }
                    onSelect(data)
                }
            }
        } label: {
            Text("Testporträt verwenden")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.actionPrimary)
                .frame(minHeight: VSize.minTouchTarget)
                .contentShape(Rectangle())
        }
    }
}
#endif

private struct SelfiePreview: View {
    var failure: ColorAnalysisFailure?

    var body: some View {
        SelfieView(failure: failure, onSelfie: { _, _ in }, onCaptureFailed: {}, onDenied: {}, onQuestionnaire: {})
    }
}

#Preview("Light") { SelfiePreview() }
#Preview("Dark · zu dunkel") { SelfiePreview(failure: .tooDark).preferredColorScheme(.dark) }
