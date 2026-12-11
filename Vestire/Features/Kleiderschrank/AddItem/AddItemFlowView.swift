import SwiftUI
import PhotosUI
import DesignSystem
import VestireCore

/// "Teil hinzufügen" sheet: source → cut-out → result / failure → details → saved
/// (K-01, K-02, K-03, K-04).
struct AddItemFlowView: View {
    @State private var model: AddItemModel
    @State private var librarySelection: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss

    init(model: AddItemModel = AddItemModel()) {
        _model = State(initialValue: model)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch model.phase {
                case .source:
                    AddItemSourceView(model: model)
                case .processing:
                    CutoutProcessingView(model: model)
                case .result:
                    CutoutResultView(model: model)
                case .failure:
                    CutoutFailureView(model: model)
                case .saved:
                    ItemSavedView(model: model) { dismiss() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(VColor.background)
            .animation(.easeInOut(duration: 0.25), value: model.phase)
            .navigationTitle(model.phase == .saved ? "" : "Teil hinzufügen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if model.phase != .saved {
                        Button("Abbrechen", systemImage: "xmark") {
                            model.cancelProcessing()
                            dismiss()
                        }
                        .accessibilityLabel("Teil hinzufügen abbrechen")
                    }
                }
            }
            .navigationDestination(isPresented: $model.showsDetails) {
                AddItemDetailsView(model: model)
            }
        }
        .photosPicker(isPresented: $model.isLibraryPresented, selection: $librarySelection, matching: .images)
        .onChange(of: librarySelection) { _, item in
            guard let item else { return }
            librarySelection = nil
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    model.process(data)
                }
            }
        }
        .fullScreenCover(isPresented: $model.isCameraPresented) {
            CameraPicker { data in model.process(data) }
                .ignoresSafeArea()
        }
        .interactiveDismissDisabled(model.phase != .source && model.phase != .saved)
    }
}

// MARK: - Step 1 · Source (Flow-12)

struct AddItemSourceView: View {
    let model: AddItemModel

    var body: some View {
        VEmptyState(
            systemImage: "camera",
            title: "Neues Teil fotografieren",
            message: "Leg das Teil auf eine ruhige, helle Fläche. Vestire stellt es direkt auf deinem iPhone frei."
        ) {
            if model.isCameraAvailable {
                VButton("Foto aufnehmen") { model.takePhoto() }
            }
            VButton("Aus Mediathek wählen", kind: model.isCameraAvailable ? .secondary : .primary) {
                model.chooseFromLibrary()
            }
            #if DEBUG
            VButton("Beispielfoto verwenden", kind: .tertiary) { model.processSamplePhoto() }
                .accessibilityHint("Nur in Entwicklungs-Builds: nutzt ein mitgeliefertes Foto")
            #endif
        }
        .padding(VSpacing.m)
    }
}

// MARK: - Step 2 · Processing

struct CutoutProcessingView: View {
    let model: AddItemModel

    var body: some View {
        VStack(spacing: VSpacing.l) {
            Spacer()
            if let original = model.original {
                Image(uiImage: original)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 280)
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                    .opacity(0.5)
                    .accessibilityLabel("Originalfoto")
            }
            VStack(spacing: VSpacing.s) {
                ProgressView()
                    .controlSize(.large)
                    .tint(VColor.actionPrimary)
                Text("Wird freigestellt …")
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(VColor.textPrimary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.updatesFrequently)
            Spacer()
            VButton("Abbrechen", kind: .tertiary) { model.cancelProcessing() }
                .accessibilityLabel("Freistellen abbrechen")
        }
        .padding(VSpacing.m)
        .onAppear {
            AccessibilityNotification.Announcement("Wird freigestellt").post()
        }
    }
}

// MARK: - Previews

#Preview("Light · Quelle") {
    AddItemFlowView()
}

#Preview("Dark · Quelle") {
    AddItemFlowView()
        .preferredColorScheme(.dark)
}

#Preview("Light · Freistellen") {
    AddItemFlowView(model: .preview(.processing))
}

#Preview("Dark · Freistellen") {
    AddItemFlowView(model: .preview(.processing))
        .preferredColorScheme(.dark)
}
