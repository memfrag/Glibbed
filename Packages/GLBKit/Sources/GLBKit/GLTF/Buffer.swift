//
//  Buffer.swift
//

import Foundation
import OrderedCollections

public struct Buffer: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var uri: String?
    public var byteLength: Int

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(name: String? = nil, uri: String? = nil, byteLength: Int = 0) {
        self.name = name
        self.uri = uri
        self.byteLength = byteLength
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, uri, byteLength, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        uri        = try c.decodeIfPresent(String.self, forKey: .uri)
        byteLength = try c.decode(Int.self, forKey: .byteLength)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(uri, forKey: .uri)
        try c.encode(byteLength, forKey: .byteLength)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
