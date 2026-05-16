//
//  JSONObject.swift
//

import Foundation
import OrderedCollections

/// An ordered mapping from `String` keys to ``JSONValue``, with Codable conformance
/// that encodes as a proper JSON *object* (not an array of key-value pairs, which is
/// what `OrderedDictionary`'s default Codable produces).
///
/// Key insertion order is preserved through encode/decode round trips against
/// `JSONEncoder` / `JSONDecoder`.
public struct JSONObject: Hashable, Sendable {

    public var dictionary: OrderedDictionary<String, JSONValue>

    public init(_ dictionary: OrderedDictionary<String, JSONValue> = [:]) {
        self.dictionary = dictionary
    }

    public var isEmpty: Bool { dictionary.isEmpty }
    public var count: Int { dictionary.count }
    public var keys: some Collection<String> { dictionary.keys }
    public var values: some Collection<JSONValue> { dictionary.values }

    public subscript(key: String) -> JSONValue? {
        get { dictionary[key] }
        set { dictionary[key] = newValue }
    }

    public mutating func removeValue(forKey key: String) -> JSONValue? {
        dictionary.removeValue(forKey: key)
    }

    public mutating func removeAll() { dictionary.removeAll() }
}

extension JSONObject: ExpressibleByDictionaryLiteral {
    public init(dictionaryLiteral elements: (String, JSONValue)...) {
        var dict: OrderedDictionary<String, JSONValue> = [:]
        for (k, v) in elements { dict[k] = v }
        self.dictionary = dict
    }
}

extension JSONObject: Sequence {
    public func makeIterator() -> OrderedDictionary<String, JSONValue>.Iterator {
        dictionary.makeIterator()
    }
}

extension JSONObject: Codable {

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: AnyCodingKey.self)
        var dict: OrderedDictionary<String, JSONValue> = [:]
        for key in container.allKeys {
            dict[key.stringValue] = try container.decode(JSONValue.self, forKey: key)
        }
        self.dictionary = dict
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: AnyCodingKey.self)
        for (key, value) in dictionary {
            try container.encode(value, forKey: AnyCodingKey(key))
        }
    }
}
