//
//  MaterialSummary.swift
//

import SwiftUI
import GLBKit

/// Compact card-style summary of a material: name, texture thumbnails, base color
/// swatch, metallic/roughness factors, and a jump-to-inspector button. Used by
/// `MeshInspector` to inline the materials a mesh references.
struct MaterialSummary: View {

    let materialIndex: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let material = document.file?.gltf.materials?[safe: materialIndex] {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(material.name ?? "Material \(materialIndex)")
                        .font(.callout.weight(.semibold))
                    Text("[\(materialIndex)]")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        document.selection = "materials/\(materialIndex)"
                    } label: {
                        Image(systemName: "arrow.up.forward.square")
                    }
                    .buttonStyle(.borderless)
                    .help("Open in inspector")
                }

                let slots = textureSlots(material)
                if !slots.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(slots, id: \.0) { name, texIdx in
                            VStack(spacing: 3) {
                                GLBImageThumbnail(texture: texIdx, size: 42)
                                Text(name)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                }

                if let pbr = material.pbrMetallicRoughness {
                    HStack(spacing: 10) {
                        if let c = pbr.baseColorFactor, c.count >= 3 {
                            HStack(spacing: 4) {
                                colorSwatch(r: c[0], g: c[1], b: c[2],
                                            a: c.count >= 4 ? c[3] : 1)
                                Text(colorText(c))
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        if let m = pbr.metallicFactor {
                            Text("M \(String(format: "%.2f", m))")
                                .font(.caption.monospaced())
                        }
                        if let r = pbr.roughnessFactor {
                            Text("R \(String(format: "%.2f", r))")
                                .font(.caption.monospaced())
                        }
                        Spacer(minLength: 0)
                    }
                }

                if let alpha = material.alphaMode, alpha != "OPAQUE" {
                    Text("Alpha: \(alpha)").font(.caption).foregroundStyle(.secondary)
                }
                if material.doubleSided == true {
                    Text("Double-sided").font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background.opacity(0.4))
            .overlay(
                RoundedRectangle(cornerRadius: 6).stroke(.separator, lineWidth: 1)
            )
        }
    }

    private func textureSlots(_ m: GLBKit.Material) -> [(String, Int)] {
        var slots: [(String, Int)] = []
        if let t = m.pbrMetallicRoughness?.baseColorTexture { slots.append(("Color", t.index)) }
        if let t = m.pbrMetallicRoughness?.metallicRoughnessTexture { slots.append(("M/R", t.index)) }
        if let t = m.normalTexture    { slots.append(("Normal", t.index)) }
        if let t = m.occlusionTexture { slots.append(("AO", t.index)) }
        if let t = m.emissiveTexture  { slots.append(("Emit", t.index)) }
        return slots
    }

    private func colorSwatch(r: Double, g: Double, b: Double, a: Double) -> some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(Color(red: r, green: g, blue: b).opacity(a))
            .frame(width: 18, height: 18)
            .overlay(RoundedRectangle(cornerRadius: 3).stroke(.separator, lineWidth: 1))
    }

    private func colorText(_ c: [Double]) -> String {
        let parts = c.prefix(4).map { String(format: "%.2f", $0) }
        return "[\(parts.joined(separator: ", "))]"
    }
}
