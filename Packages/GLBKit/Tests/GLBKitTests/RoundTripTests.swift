//
//  RoundTripTests.swift
//

import Foundation
import Testing
@testable import GLBKit

@Suite struct RoundTripTests {

    @Test func minimalRoundTrip() throws {
        let original = SyntheticGLB.makeMinimal()
        let encoded = try original.encode()
        let reloaded = try GLBFile.load(from: encoded)

        #expect(reloaded.gltf.asset.version == original.gltf.asset.version)
        #expect(reloaded.gltf.scenes?.count == original.gltf.scenes?.count)
        #expect(reloaded.gltf.nodes?.count == original.gltf.nodes?.count)
        #expect(reloaded.gltf.meshes?.count == original.gltf.meshes?.count)
        #expect(reloaded.gltf.buffers?.first?.byteLength == original.gltf.buffers?.first?.byteLength)
        #expect(reloaded.bin == original.bin)
    }

    @Test func reEncodeIsStableWithinProcess() throws {
        let original = SyntheticGLB.makeMinimal()
        let encoded1 = try original.encode()
        let reloaded = try GLBFile.load(from: encoded1)
        let encoded2 = try reloaded.encode()
        let again = try GLBFile.load(from: encoded2)
        // Cross-encoding byte stability isn't guaranteed (Foundation's JSONDecoder
        // doesn't return object keys in source order), but the second decode must
        // produce a structurally equivalent file.
        #expect(again.gltf.asset.version == original.gltf.asset.version)
        #expect(again.gltf.nodes?.count == original.gltf.nodes?.count)
        #expect(again.bin == original.bin)
    }
}
