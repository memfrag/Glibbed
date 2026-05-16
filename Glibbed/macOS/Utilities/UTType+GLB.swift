//
//  UTType+GLB.swift
//

import UniformTypeIdentifiers

extension UTType {

    /// glTF binary container (`.glb`, `model/gltf-binary`).
    nonisolated public static let glb = UTType(importedAs: "model.gltf-binary",
                                               conformingTo: .data)
}
