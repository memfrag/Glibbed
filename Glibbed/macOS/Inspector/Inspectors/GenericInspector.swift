//
//  GenericInspector.swift
//

import SwiftUI
import GLBKit

/// Read-only fallback inspector for tree entries with no dedicated inspector
/// (textures, images, samplers, accessors, bufferViews, buffers, extension entries,
/// or top-level group rows).
struct GenericInspector: View {

    let kind: TreeNode.Kind
    @Environment(GLBDocument.self) private var document

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(.headline)
                if let body = bodyText {
                    Text(body).font(.system(.body, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
                if let json = jsonValue() {
                    Divider()
                    JSONValueView(value: json)
                }
            }
            .padding(12)
        }
    }

    private var title: String {
        switch kind {
        case .group(let g):           return g.title
        case .scene(let i):           return "Scene \(i)"
        case .node(let i):            return "Node \(i)"
        case .mesh(let i):            return "Mesh \(i)"
        case .material(let i):        return "Material \(i)"
        case .texture(let i):         return "Texture \(i)"
        case .image(let i):           return "Image \(i)"
        case .sampler(let i):         return "Sampler \(i)"
        case .camera(let i):          return "Camera \(i)"
        case .accessor(let i):        return "Accessor \(i)"
        case .bufferView(let i):      return "BufferView \(i)"
        case .buffer(let i):          return "Buffer \(i)"
        case .animation(let i):       return "Animation \(i)"
        case .skin(let i):            return "Skin \(i)"
        case .extensionEntry(let n):  return "Extension: \(n)"
        }
    }

    private var bodyText: String? {
        guard let f = document.file else { return nil }
        switch kind {
        case .texture(let i):
            guard let t = f.gltf.textures?[safe: i] else { return nil }
            return "source: \(t.source.map(String.init) ?? "—")  sampler: \(t.sampler.map(String.init) ?? "—")"
        case .image(let i):
            guard let im = f.gltf.images?[safe: i] else { return nil }
            return "mimeType: \(im.mimeType ?? "—")  uri: \(im.uri ?? "(embedded)")"
        case .sampler(let i):
            guard let s = f.gltf.samplers?[safe: i] else { return nil }
            return "magFilter: \(s.magFilter.map(String.init) ?? "—") minFilter: \(s.minFilter.map(String.init) ?? "—")"
        case .accessor(let i):
            guard let a = f.gltf.accessors?[safe: i] else { return nil }
            return "type: \(a.type) componentType: \(a.componentType) count: \(a.count) bufferView: \(a.bufferView.map(String.init) ?? "—")"
        case .bufferView(let i):
            guard let v = f.gltf.bufferViews?[safe: i] else { return nil }
            return "buffer: \(v.buffer) offset: \(v.byteOffset ?? 0) length: \(v.byteLength)"
        case .buffer(let i):
            guard let b = f.gltf.buffers?[safe: i] else { return nil }
            return "byteLength: \(b.byteLength)\(b.uri.map { " uri: \($0)" } ?? "")"
        default:
            return nil
        }
    }

    private func jsonValue() -> JSONValue? {
        guard case .extensionEntry(let key) = kind,
              let value = document.file?.gltf.extensions?[key] else { return nil }
        return value
    }
}
