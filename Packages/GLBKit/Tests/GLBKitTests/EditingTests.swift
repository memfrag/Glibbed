//
//  EditingTests.swift
//

import Foundation
import Testing
@testable import GLBKit

@Suite struct EditingTests {

    @Test func removeNodeClearsReferencesAndGCsOrphans() throws {
        var file = SyntheticGLB.makeMinimal()
        // Add a camera node and a camera entry.
        var nodes = file.gltf.nodes ?? []
        nodes.append(Node(name: "Cam", camera: 0))
        file.gltf.nodes = nodes
        file.gltf.scenes?[0].nodes = [0, 1]
        file.gltf.cameras = [Camera(name: "Default", type: "perspective",
                                    perspective: Camera.Perspective(yfov: 1.0, znear: 0.1))]

        try file.removeNode(at: 1)

        #expect(file.gltf.nodes?.count == 1)
        // Camera GC'd because no node references it anymore.
        #expect(file.gltf.cameras == nil)
        // Scene references updated.
        #expect(file.gltf.scenes?[0].nodes == [0])
    }

    @Test func removeSceneReassignsDefault() throws {
        var file = SyntheticGLB.makeMinimal()
        file.gltf.scenes = [Scene(name: "A"), Scene(name: "B")]
        file.gltf.scene = 1
        try file.removeScene(at: 1)
        // gltf.scene was 1 (the removed one) → falls back to 0
        #expect(file.gltf.scene == 0)
        #expect(file.gltf.scenes?.count == 1)
    }

    @Test func renameUpdatesName() throws {
        var file = SyntheticGLB.makeMinimal()
        try file.renameNode(at: 0, to: "Renamed")
        #expect(file.gltf.nodes?[0].name == "Renamed")
    }

    @Test func removeNodeReEncodes() throws {
        var file = SyntheticGLB.makeMinimal()
        try file.removeNode(at: 0)
        // Even after orphaning everything, encoding + reloading must succeed.
        let data = try file.encode()
        _ = try GLBFile.load(from: data)
    }
}
