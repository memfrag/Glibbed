//
//  MaterialInspector.swift
//

import SwiftUI
import GLBKit

struct MaterialInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let material = document.file?.gltf.materials?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Material \(index)").font(.headline)
                    RenameField(placeholder: "Name", value: material.name) { name in
                        document.renameMaterial(at: index, to: name)
                    }
                    Divider()

                    let slots = textureSlots(material)
                    if !slots.isEmpty {
                        Text("Textures").font(.subheadline).foregroundStyle(.secondary)
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(slots, id: \.0) { label, textureIndex in
                                HStack(spacing: 10) {
                                    GLBImageThumbnail(texture: textureIndex, size: 56)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(label).font(.callout)
                                        Text("texture \(textureIndex)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 0)
                                }
                            }
                        }
                        Divider()
                    }

                    if let pbr = material.pbrMetallicRoughness {
                        Text("PBR Metallic Roughness").font(.subheadline).foregroundStyle(.secondary)
                        if let c = pbr.baseColorFactor { fieldRow("Base color", value: vecText(c)) }
                        if let m = pbr.metallicFactor  { fieldRow("Metallic",   value: String(format: "%.3f", m)) }
                        if let r = pbr.roughnessFactor { fieldRow("Roughness",  value: String(format: "%.3f", r)) }
                    }
                    if let alpha = material.alphaMode    { fieldRow("Alpha mode",    value: alpha) }
                    if let ds = material.doubleSided     { fieldRow("Double-sided",  value: String(ds)) }
                    extrasSection(extras: material.extras,
                                  extensions: material.extensions,
                                  unknown: material.unknownFields)
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeMaterial(at: index)
                } label: {
                    Label("Remove Material", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Material not found", systemImage: "questionmark.circle")
        }
    }

    private func textureSlots(_ m: GLBKit.Material) -> [(String, Int)] {
        var slots: [(String, Int)] = []
        if let t = m.pbrMetallicRoughness?.baseColorTexture { slots.append(("Base color", t.index)) }
        if let t = m.pbrMetallicRoughness?.metallicRoughnessTexture { slots.append(("Metallic / roughness", t.index)) }
        if let t = m.normalTexture    { slots.append(("Normal", t.index)) }
        if let t = m.occlusionTexture { slots.append(("Occlusion", t.index)) }
        if let t = m.emissiveTexture  { slots.append(("Emissive", t.index)) }
        return slots
    }

    private func vecText(_ v: [Double]) -> String {
        "[\(v.map { String(format: "%.3f", $0) }.joined(separator: ", "))]"
    }
}
