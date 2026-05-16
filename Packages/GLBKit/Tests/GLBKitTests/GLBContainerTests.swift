//
//  GLBContainerTests.swift
//

import Foundation
import Testing
@testable import GLBKit

@Suite struct GLBContainerTests {

    @Test func roundTripMinimal() throws {
        let json = Data("{\"a\":1}".utf8)
        let bin = Data([0xDE, 0xAD, 0xBE, 0xEF])
        let encoded = GLBContainer.encode(json: json, bin: bin)
        let parsed = try GLBContainer.parse(encoded)
        #expect(parsed.json == json)
        #expect(parsed.bin == bin)
        #expect(parsed.unknownChunks.isEmpty)
    }

    @Test func rejectsBadMagic() throws {
        var data = Data(repeating: 0, count: 12)
        data[0] = 0x42
        #expect(throws: GLBError.self) {
            _ = try GLBContainer.parse(data)
        }
    }

    @Test func rejectsWrongVersion() throws {
        let json = Data("{}".utf8)
        var encoded = GLBContainer.encode(json: json, bin: nil)
        encoded[4] = 99
        // Length is now wrong-version detected first OR length mismatch detected first;
        // either way it must throw.
        #expect(throws: GLBError.self) {
            _ = try GLBContainer.parse(encoded)
        }
    }

    @Test func preservesUnknownChunk() throws {
        let json = Data("{\"asset\":{\"version\":\"2.0\"}}".utf8)
        let unknown = GLBContainer.UnknownChunk(type: 0xDEADBEEF, payload: Data([1, 2, 3, 4, 5]))
        let encoded = GLBContainer.encode(json: json, bin: nil, unknownChunks: [unknown])
        let parsed = try GLBContainer.parse(encoded)
        #expect(parsed.unknownChunks.count == 1)
        #expect(parsed.unknownChunks[0].type == 0xDEADBEEF)
        // Payload may include trailing zero-padding after the round trip.
        #expect(parsed.unknownChunks[0].payload.prefix(5) == Data([1, 2, 3, 4, 5]))
    }
}
