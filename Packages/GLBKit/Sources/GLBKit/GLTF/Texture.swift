//
//  Texture.swift
//

import Foundation
import OrderedCollections

public struct Texture: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var sampler: Int?
    public var source: Int?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(name: String? = nil, sampler: Int? = nil, source: Int? = nil) {
        self.name = name
        self.sampler = sampler
        self.source = source
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, sampler, source, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        sampler    = try c.decodeIfPresent(Int.self, forKey: .sampler)
        source     = try c.decodeIfPresent(Int.self, forKey: .source)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(sampler, forKey: .sampler)
        try c.encodeIfPresent(source, forKey: .source)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
