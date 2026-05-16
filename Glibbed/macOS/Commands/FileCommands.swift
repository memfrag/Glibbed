//
//  FileCommands.swift
//

import SwiftUI

/// File menu: Open / Open Recent / Save / Save As / Close. Flips signals on
/// `GLBDocument`; the actual file-picker UI lives in `RootContentView` because
/// SwiftUI's `fileImporter`/`fileExporter` modifiers must be attached to a View.
struct FileCommands: Commands {

    let document: GLBDocument

    var body: some Commands {
        CommandGroup(replacing: .newItem) {}

        CommandGroup(replacing: .importExport) {
            Button("Open…") { document.requestOpen() }
                .keyboardShortcut("o", modifiers: .command)

            Menu("Open Recent") {
                if document.recents.urls.isEmpty {
                    Text("No Recent Items").foregroundStyle(.secondary)
                } else {
                    ForEach(document.recents.urls, id: \.self) { url in
                        Button(url.lastPathComponent) { document.requestOpen(url) }
                    }
                    Divider()
                    Button("Clear Menu") { document.recents.clear() }
                }
            }

            Divider()

            Button("Save") { document.save() }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(document.file == nil || document.fileURL == nil || !document.isDirty)

            Button("Save As…") { document.saveAsRequested = true }
                .keyboardShortcut("s", modifiers: [.command, .shift])
                .disabled(document.file == nil)

            Divider()

            Button("Close") { document.requestClose() }
                .keyboardShortcut("w", modifiers: .command)
                .disabled(document.file == nil)
        }
    }
}
