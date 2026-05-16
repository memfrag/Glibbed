//
//  JSONValueTests.swift
//

import Foundation
import Testing
import OrderedCollections
@testable import GLBKit

@Suite struct JSONValueTests {

    @Test func roundTripNumbers() throws {
        let value: JSONValue = .object([
            "i": .int(42),
            "d": .double(3.14),
            "ints": .array([.int(1), .int(2), .int(3)])
        ])
        let data = try JSONEncoder().encode(value)
        let decoded = try JSONDecoder().decode(JSONValue.self, from: data)
        // Content equality regardless of key order (Foundation's JSONDecoder doesn't
        // preserve object-key source order in allKeys).
        guard case .object(let dict) = decoded else { Issue.record("not object"); return }
        #expect(dict.dictionary["i"] == .int(42))
        #expect(dict.dictionary["d"] == .double(3.14))
        #expect(dict.dictionary["ints"] == .array([.int(1), .int(2), .int(3)]))
    }

    @Test func keyOrderPreservedOnEncode() throws {
        let value: JSONValue = .object([
            "z": .int(1),
            "a": .int(2),
            "m": .int(3)
        ])
        let data = try JSONEncoder().encode(value)
        let json = String(decoding: data, as: UTF8.self)
        // Encoder must emit keys in insertion order (JSONObject's keyed container).
        #expect(json == #"{"z":1,"a":2,"m":3}"#)
    }

    @Test func intStaysInt() throws {
        let value: JSONValue = .int(42)
        let data = try JSONEncoder().encode(value)
        let json = String(decoding: data, as: UTF8.self)
        #expect(json == "42")
        let decoded = try JSONDecoder().decode(JSONValue.self, from: data)
        guard case .int = decoded else { Issue.record("expected .int, got \(decoded)"); return }
    }

    @Test func nullArrayObject() throws {
        let value: JSONValue = .object([
            "n": .null,
            "a": .array([.bool(true), .string("hi"), .null])
        ])
        let data = try JSONEncoder().encode(value)
        let decoded = try JSONDecoder().decode(JSONValue.self, from: data)
        guard case .object(let dict) = decoded else { Issue.record("not object"); return }
        #expect(dict.dictionary["n"] == .null)
        #expect(dict.dictionary["a"] == .array([.bool(true), .string("hi"), .null]))
    }
}
