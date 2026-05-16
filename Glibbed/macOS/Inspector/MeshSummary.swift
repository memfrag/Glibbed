//
//  MeshSummary.swift
//

import SwiftUI
import GLBKit

/// Compact card summary of a mesh: name, primitive count, jump-button, and
/// inline `MaterialSummary` cards for every material referenced by its
/// primitives. Used by `NodeInspector` to expose mesh + material details for a
/// node without making the user navigate away.
struct MeshSummary: View {

    let meshIndex: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let mesh = document.file?.gltf.meshes?[safe: meshIndex] {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(mesh.name ?? "Mesh \(meshIndex)")
                        .font(.callout.weight(.semibold))
                    Text("[\(meshIndex)]")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        document.selection = "meshes/\(meshIndex)"
                    } label: {
                        Image(systemName: "arrow.up.forward.square")
                    }
                    .buttonStyle(.borderless)
                    .help("Open in inspector")
                }

                Text("\(mesh.primitives.count) primitive\(mesh.primitives.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                let materialIndices = orderedUniqueMaterialIndices(in: mesh)
                if !materialIndices.isEmpty {
                    Divider()
                    Text("Materials").font(.caption).foregroundStyle(.secondary)
                    ForEach(materialIndices, id: \.self) { matIdx in
                        MaterialSummary(materialIndex: matIdx)
                    }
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

    private func orderedUniqueMaterialIndices(in mesh: GLBKit.Mesh) -> [Int] {
        var seen: Set<Int> = []
        var result: [Int] = []
        for prim in mesh.primitives {
            if let m = prim.material, seen.insert(m).inserted {
                result.append(m)
            }
        }
        return result
    }
}
