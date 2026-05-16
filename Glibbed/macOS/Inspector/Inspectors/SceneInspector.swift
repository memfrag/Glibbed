//
//  SceneInspector.swift
//

import SwiftUI
import GLBKit

struct SceneInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let scene = document.file?.gltf.scenes?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Scene \(index)").font(.headline)
                    RenameField(placeholder: "Name", value: scene.name) { name in
                        document.renameScene(at: index, to: name)
                    }
                    Divider()
                    if let nodes = scene.nodes {
                        fieldRow("Root nodes", value: nodes.map(String.init).joined(separator: ", "))
                    }
                    if document.file?.gltf.scene == index {
                        Text("Default scene").font(.caption).foregroundStyle(.secondary)
                    }
                    extrasSection(extras: scene.extras,
                                  extensions: scene.extensions,
                                  unknown: scene.unknownFields)
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeScene(at: index)
                } label: {
                    Label("Remove Scene", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Scene not found", systemImage: "questionmark.circle")
        }
    }
}

// MARK: - Shared inspector helpers

@MainActor
func fieldRow(_ label: String, value: String?) -> some View {
    HStack(alignment: .firstTextBaseline) {
        Text(label).foregroundStyle(.secondary)
        Spacer()
        Text(value ?? "—").font(.system(.body, design: .monospaced))
    }
}

@MainActor @ViewBuilder
func extrasSection(extras: JSONValue?, extensions: JSONObject?, unknown: JSONObject) -> some View {
    if extras != nil || (extensions?.isEmpty == false) || !unknown.isEmpty {
        Divider()
        Text("Extras / Unknown").font(.subheadline).foregroundStyle(.secondary)
        if let e = extras { JSONValueView(value: e, label: "extras") }
        if let ext = extensions, !ext.isEmpty {
            JSONValueView(value: .object(ext), label: "extensions")
        }
        if !unknown.isEmpty {
            JSONValueView(value: .object(unknown), label: "unknown")
        }
    }
}
