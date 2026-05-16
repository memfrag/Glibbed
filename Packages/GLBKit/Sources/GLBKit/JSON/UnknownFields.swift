//
//  UnknownFields.swift
//

import Foundation
import OrderedCollections

/// Helpers for capturing and emitting JSON keys not enumerated in a struct's
/// `CodingKeys`. Decoders that use these helpers preserve unknown fields verbatim
/// through a round trip.
enum UnknownFields {

    /// Decode every key not in `knownKeys` into a JSONObject preserving source order.
    static func decode<K>(
        from decoder: Decoder,
        knownKeys: K.Type
    ) throws -> JSONObject
    where K: CodingKey & CaseIterable & RawRepresentable, K.RawValue == String {
        let known = Set(K.allCases.map(\.rawValue))
        let any = try decoder.container(keyedBy: AnyCodingKey.self)
        var dict: OrderedDictionary<String, JSONValue> = [:]
        for key in any.allKeys where !known.contains(key.stringValue) {
            dict[key.stringValue] = try any.decode(JSONValue.self, forKey: key)
        }
        return JSONObject(dict)
    }

    /// Encode unknown fields into the encoder's keyed container. Call this BEFORE
    /// encoding the typed keys so that any colliding typed key overwrites the
    /// unknown one (typed values are the source of truth).
    static func encode(
        _ fields: JSONObject,
        to encoder: Encoder
    ) throws {
        guard !fields.isEmpty else { return }
        var container = encoder.container(keyedBy: AnyCodingKey.self)
        for (key, value) in fields {
            try container.encode(value, forKey: AnyCodingKey(key))
        }
    }
}
