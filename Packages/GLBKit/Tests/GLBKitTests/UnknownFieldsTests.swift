//
//  UnknownFieldsTests.swift
//

import Foundation
import Testing
import OrderedCollections
@testable import GLBKit

@Suite struct UnknownFieldsTests {

    @Test func nodeUnknownFieldsRoundTrip() throws {
        var file = SyntheticGLB.makeMinimal()
        file.gltf.nodes?[0].unknownFields = [
            "_myExtra": .int(42),
            "_nested": .object(["a": .array([.int(1), .int(2), .int(3)])])
        ]
        let encoded = try file.encode()
        let reloaded = try GLBFile.load(from: encoded)
        let fields = reloaded.gltf.nodes?[0].unknownFields ?? [:]
        #expect(fields["_myExtra"] == .int(42))
        #expect(fields["_nested"] == .object(["a": .array([.int(1), .int(2), .int(3)])]))
    }

    @Test func nestedStructUnknownFieldsRoundTrip() throws {
        var file = SyntheticGLB.makeMinimal()
        var pbr = file.gltf.materials?[0].pbrMetallicRoughness ?? PBRMetallicRoughness()
        pbr.unknownFields = ["_vendorTag": .string("acme")]
        file.gltf.materials?[0].pbrMetallicRoughness = pbr

        let encoded = try file.encode()
        let reloaded = try GLBFile.load(from: encoded)
        let fields = reloaded.gltf.materials?[0].pbrMetallicRoughness?.unknownFields ?? [:]
        #expect(fields["_vendorTag"] == .string("acme"))
    }

    @Test func extrasAndExtensionsRoundTrip() throws {
        var file = SyntheticGLB.makeMinimal()
        file.gltf.nodes?[0].extras = .object(["author": .string("test")])
        file.gltf.nodes?[0].extensions = ["KHR_test": .object(["foo": .int(1)])]
        let encoded = try file.encode()
        let reloaded = try GLBFile.load(from: encoded)
        #expect(reloaded.gltf.nodes?[0].extras == .object(["author": .string("test")]))
        #expect(reloaded.gltf.nodes?[0].extensions?["KHR_test"]
                == .object(["foo": .int(1)]))
    }
}
