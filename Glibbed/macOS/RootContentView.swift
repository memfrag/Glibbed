//
//  RootContentView.swift
//

import SwiftUI

/// Hosts the Sidebar plus the SwiftUI modifiers (`fileImporter`, `fileExporter`,
/// alerts, confirmation dialogs) that have to live on a `View` rather than on
/// `Commands`.
struct RootContentView: View {

    @Environment(GLBDocument.self) private var document

    var body: some View {
        @Bindable var doc = document
        Sidebar()
            .fileImporter(
                isPresented: $doc.openRequested,
                allowedContentTypes: [.glb]
            ) { result in
                switch result {
                case .success(let url):
                    document.startOpen(url)
                case .failure(let error):
                    document.lastError = .init(
                        kind: .openFailed(url: URL(fileURLWithPath: "(picker)")),
                        message: (error as? LocalizedError)?.errorDescription ?? "\(error)")
                }
            }
            .fileExporter(
                isPresented: $doc.saveAsRequested,
                document: saveAsDocument(),
                contentType: .glb,
                defaultFilename: defaultFilename()
            ) { result in
                if case .success(let url) = result {
                    document.saveAs(to: url)
                }
            }
            .confirmationDialog(
                "Save changes to \(document.fileURL?.lastPathComponent ?? "Untitled")?",
                isPresented: Binding(
                    get: { document.pendingConfirmation != nil },
                    set: { if !$0 { document.cancelConfirmation() } }
                ),
                titleVisibility: .visible,
                presenting: document.pendingConfirmation
            ) { _ in
                Button("Save") { document.continueAfterConfirmation(saving: true) }
                Button("Don't Save", role: .destructive) {
                    document.continueAfterConfirmation(saving: false)
                }
                Button("Cancel", role: .cancel) { document.cancelConfirmation() }
            }
            .alert(item: $doc.lastError) { err in
                Alert(title: Text(err.title),
                      message: Text(err.message),
                      dismissButton: .default(Text("OK")))
            }
    }

    private func saveAsDocument() -> GLBFileDocumentWrapper? {
        guard let file = document.file,
              let data = try? file.encode() else { return nil }
        return GLBFileDocumentWrapper(data: data)
    }

    private func defaultFilename() -> String {
        document.fileURL?.deletingPathExtension().lastPathComponent ?? "Untitled"
    }
}
