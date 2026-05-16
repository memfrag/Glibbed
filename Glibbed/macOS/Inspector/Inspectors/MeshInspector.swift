//
//  MeshInspector.swift
//

import SwiftUI
import GLBKit

struct MeshInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let mesh = document.file?.gltf.meshes?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Mesh \(index)").font(.headline)
                    RenameField(placeholder: "Name", value: mesh.name) { name in
                        document.renameMesh(at: index, to: name)
                    }
                    Divider()
                    fieldRow("Primitives", value: "\(mesh.primitives.count)")
                    ForEach(Array(mesh.primitives.enumerated()), id: \.offset) { i, prim in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Primitive \(i)").font(.caption).foregroundStyle(.secondary)
                            ForEach(Array(prim.attributes.keys.sorted()), id: \.self) { key in
                                fieldRow("  \(key)", value: "accessor \(prim.attributes[key]!)")
                            }
                            if let m = prim.material { fieldRow("  material", value: "\(m)") }
                            if let i = prim.indices  { fieldRow("  indices",  value: "accessor \(i)") }
                        }
                    }

                    if let gltf = document.file?.gltf,
                       let bounds = MeshBoundsCalculator.localBounds(of: mesh, in: gltf) {
                        Divider()
                        BoundsSection(title: "Bounds (local)", bounds: bounds)
                    }

                    let materialIndices = orderedUniqueMaterialIndices(in: mesh)
                    if !materialIndices.isEmpty {
                        Divider()
                        Text("Materials").font(.subheadline).foregroundStyle(.secondary)
                        ForEach(materialIndices, id: \.self) { matIdx in
                            MaterialSummary(materialIndex: matIdx)
                        }
                    }

                    extrasSection(extras: mesh.extras,
                                  extensions: mesh.extensions,
                                  unknown: mesh.unknownFields)
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeMesh(at: index)
                } label: {
                    Label("Remove Mesh", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Mesh not found", systemImage: "questionmark.circle")
        }
    }

    /// Material indices referenced by the mesh's primitives, deduplicated but
    /// preserving the order in which they first appear.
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
