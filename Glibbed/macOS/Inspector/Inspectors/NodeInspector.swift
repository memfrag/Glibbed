//
//  NodeInspector.swift
//

import SwiftUI
import GLBKit

struct NodeInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let node = document.file?.gltf.nodes?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Node \(index)").font(.headline)

                    RenameField(placeholder: "Name", value: node.name) { newName in
                        document.renameNode(at: index, to: newName)
                    }

                    Divider()

                    fieldRow("Mesh", value: node.mesh.map(String.init))
                    fieldRow("Camera", value: node.camera.map(String.init))
                    fieldRow("Skin", value: node.skin.map(String.init))
                    if let children = node.children {
                        fieldRow("Children", value: children.map(String.init).joined(separator: ", "))
                    }

                    if let meshIdx = node.mesh {
                        Divider()
                        Text("Mesh").font(.subheadline).foregroundStyle(.secondary)
                        MeshSummary(meshIndex: meshIdx)
                    }

                    if let file = document.file,
                       let bounds = NodeBoundsCalculator.worldBounds(forNodeIndex: index, in: file) {
                        Divider()
                        BoundsSection(title: "Bounds (world)", bounds: bounds)
                    }

                    if node.translation != nil || node.rotation != nil ||
                       node.scale != nil || node.matrix != nil {
                        Divider()
                        Text("Transform").font(.subheadline).foregroundStyle(.secondary)
                        if let t = node.translation { fieldRow("Translation", value: vecText(t)) }
                        if let r = node.rotation    { fieldRow("Rotation",    value: vecText(r)) }
                        if let s = node.scale       { fieldRow("Scale",       value: vecText(s)) }
                        if let m = node.matrix      { fieldRow("Matrix",      value: vecText(m)) }
                    }

                    if !node.unknownFields.isEmpty || node.extras != nil
                        || node.extensions?.isEmpty == false {
                        Divider()
                        Text("Extras / Unknown").font(.subheadline).foregroundStyle(.secondary)
                        if let extras = node.extras {
                            JSONValueView(value: extras, label: "extras")
                        }
                        if let ext = node.extensions, !ext.isEmpty {
                            JSONValueView(value: .object(ext), label: "extensions")
                        }
                        if !node.unknownFields.isEmpty {
                            JSONValueView(value: .object(node.unknownFields), label: "unknown")
                        }
                    }
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeNode(at: index)
                } label: {
                    Label("Remove Node", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Node not found", systemImage: "questionmark.circle")
        }
    }

    private func fieldRow(_ label: String, value: String?) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value ?? "—").font(.system(.body, design: .monospaced))
        }
    }

    private func vecText(_ values: [Double]) -> String {
        "[\(values.map { String(format: "%.3f", $0) }.joined(separator: ", "))]"
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
