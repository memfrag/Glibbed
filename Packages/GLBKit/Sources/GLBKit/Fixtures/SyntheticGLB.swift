//
//  SyntheticGLB.swift
//

import Foundation
import OrderedCollections

/// Programmatically-constructed minimal `GLBFile` instances. Used by SwiftUI
/// previews and unit tests so no binary fixtures need to be committed.
public enum SyntheticGLB {

    /// A minimal but spec-shaped `GLBFile`:
    ///
    /// - 1 asset
    /// - 1 scene (default), containing 1 node
    /// - 1 node, referencing the mesh
    /// - 1 mesh with 1 triangle primitive
    /// - 1 material
    /// - 1 accessor (POSITION) + 1 bufferView + 1 buffer + 36 bytes of BIN
    public static func makeMinimal() -> GLBFile {
        // Three vertices, vec3 floats: (0,0,0), (1,0,0), (0,1,0)
        var bin = Data()
        for value in [0.0, 0, 0,  1, 0, 0,  0, 1, 0] as [Float] {
            var v = value
            withUnsafeBytes(of: &v) { bin.append(contentsOf: $0) }
        }
        let byteLength = bin.count  // 36

        let attributes: [String: Int] = ["POSITION": 0]

        var gltf = GLTF(
            asset: Asset(version: "2.0", generator: "GLBKit.SyntheticGLB"),
            scene: 0,
            scenes: [Scene(name: "Default", nodes: [0])],
            nodes: [Node(name: "Triangle", mesh: 0)],
            meshes: [Mesh(name: "TriangleMesh",
                          primitives: [Primitive(attributes: attributes, material: 0)])],
            materials: [Material(name: "DefaultMaterial",
                                 pbrMetallicRoughness: PBRMetallicRoughness(
                                    baseColorFactor: [1, 1, 1, 1],
                                    metallicFactor: 0,
                                    roughnessFactor: 1))],
            buffers: [Buffer(byteLength: byteLength)],
            bufferViews: [BufferView(buffer: 0, byteOffset: 0, byteLength: byteLength)],
            accessors: [Accessor(
                bufferView: 0,
                byteOffset: 0,
                componentType: 5126,    // FLOAT
                count: 3,
                type: "VEC3",
                max: [1, 1, 0],
                min: [0, 0, 0])]
        )
        gltf.stampIDs()
        return GLBFile(gltf: gltf, bin: bin)
    }
}
