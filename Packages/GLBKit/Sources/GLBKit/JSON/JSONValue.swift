//
//  JSONValue.swift
//

import Foundation
import OrderedCollections

/// A recursive Codable representation of arbitrary JSON. Used for `extensions`,
/// `extras`, and any unknown keys encountered during decoding so they round-trip
/// untouched.
public indirect enum JSONValue: Hashable, Sendable {
    case null
    case bool(Bool)
    case int(Int64)
    case double(Double)
    case string(String)
    case array([JSONValue])
    case object(JSONObject)

    /// Best-effort double accessor for numeric values.
    public var doubleValue: Double? {
        switch self {
        case .int(let i):    return Double(i)
        case .double(let d): return d
        default:             return nil
        }
    }

    /// Best-effort int accessor for whole-number values.
    public var intValue: Int64? {
        switch self {
        case .int(let i):    return i
        case .double(let d) where d.rounded() == d && abs(d) < Double(Int64.max):
            return Int64(d)
        default:             return nil
        }
    }
}

extension JSONValue: Codable {

    public init(from decoder: Decoder) throws {
        // Try keyed (object) container first so we preserve insertion order via JSONObject.
        if let container = try? decoder.container(keyedBy: AnyCodingKey.self) {
            var dict: OrderedDictionary<String, JSONValue> = [:]
            for key in container.allKeys {
                dict[key.stringValue] = try container.decode(JSONValue.self, forKey: key)
            }
            self = .object(JSONObject(dict))
            return
        }
        // Then try unkeyed (array).
        if var container = try? decoder.unkeyedContainer() {
            var items: [JSONValue] = []
            if let count = container.count { items.reserveCapacity(count) }
            while !container.isAtEnd {
                items.append(try container.decode(JSONValue.self))
            }
            self = .array(items)
            return
        }
        // Scalar.
        let single = try decoder.singleValueContainer()
        if single.decodeNil() {
            self = .null
            return
        }
        if let b = try? single.decode(Bool.self) {
            self = .bool(b)
            return
        }
        if let i = try? single.decode(Int64.self) {
            self = .int(i)
            return
        }
        if let d = try? single.decode(Double.self) {
            self = .double(d)
            return
        }
        if let s = try? single.decode(String.self) {
            self = .string(s)
            return
        }
        throw DecodingError.dataCorruptedError(
            in: single,
            debugDescription: "Could not decode JSONValue"
        )
    }

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .null:
            var c = encoder.singleValueContainer()
            try c.encodeNil()
        case .bool(let b):
            var c = encoder.singleValueContainer()
            try c.encode(b)
        case .int(let i):
            var c = encoder.singleValueContainer()
            try c.encode(i)
        case .double(let d):
            var c = encoder.singleValueContainer()
            try c.encode(d)
        case .string(let s):
            var c = encoder.singleValueContainer()
            try c.encode(s)
        case .array(let a):
            var c = encoder.unkeyedContainer()
            for v in a { try c.encode(v) }
        case .object(let o):
            // Encode via JSONObject's keyed-container path to preserve key order.
            try o.encode(to: encoder)
        }
    }
}
