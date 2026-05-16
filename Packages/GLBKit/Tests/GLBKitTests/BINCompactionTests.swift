//
//  BINCompactionTests.swift
//

import Foundation
import Testing
@testable import GLBKit

@Suite struct BINCompactionTests {

    @Test func droppingMiddleBufferViewShrinksBIN() throws {
        // 3 bufferViews each 16 bytes packed. Simulate GC having dropped the middle one
        // by removing it directly and updating the remaining accessor's index.
        var bin = Data()
        for i in 0..<3 {
            bin.append(contentsOf: Array(repeating: UInt8(i + 1), count: 16))
        }
        var gltf = GLTF(
            asset: Asset(version: "2.0"),
            buffers: [Buffer(byteLength: bin.count)],
            bufferViews: [
                BufferView(buffer: 0, byteOffset: 0, byteLength: 16),
                BufferView(buffer: 0, byteOffset: 16, byteLength: 16),
                BufferView(buffer: 0, byteOffset: 32, byteLength: 16)
            ],
            accessors: [
                Accessor(bufferView: 0, componentType: 5121, count: 16, type: "SCALAR"),
                Accessor(bufferView: 2, componentType: 5121, count: 16, type: "SCALAR")
            ]
        )
        gltf.stampIDs()
        var file = GLBFile(gltf: gltf, bin: bin)

        // Simulate: GC removed bufferView 1 (the middle one). Reindex the accessor that
        // previously pointed at index 2.
        file.gltf.bufferViews?.remove(at: 1)
        file.gltf.accessors?[1].bufferView = 1
        BINCompactor.run(on: &file)

        #expect(file.gltf.bufferViews?.count == 2)
        #expect(file.bin?.count == 32)
        #expect(file.gltf.bufferViews?[0].byteOffset == 0)
        #expect(file.gltf.bufferViews?[1].byteOffset == 16)
        #expect(file.gltf.buffers?[0].byteLength == 32)
    }

    @Test func alignmentBetweenRegions() throws {
        // bufferView 0 = 7 bytes; bufferView 1 = 5 bytes — both surviving via accessors.
        var bin = Data(repeating: 0xAA, count: 7)
        bin.append(Data(repeating: 0xBB, count: 5))
        var gltf = GLTF(
            asset: Asset(version: "2.0"),
            buffers: [Buffer(byteLength: bin.count)],
            bufferViews: [
                BufferView(buffer: 0, byteOffset: 0, byteLength: 7),
                BufferView(buffer: 0, byteOffset: 7, byteLength: 5)
            ],
            accessors: [
                Accessor(bufferView: 0, componentType: 5121, count: 7, type: "SCALAR"),
                Accessor(bufferView: 1, componentType: 5121, count: 5, type: "SCALAR")
            ]
        )
        gltf.stampIDs()
        var file = GLBFile(gltf: gltf, bin: bin)

        // Originally contiguous → merged into a single region; no padding added.
        BINCompactor.run(on: &file)
        #expect(file.bin?.count == 12)
        #expect(file.gltf.bufferViews?[0].byteOffset == 0)
        #expect(file.gltf.bufferViews?[1].byteOffset == 7)
    }
}
