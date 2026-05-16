//
//  Sampler.swift
//

import Foundation
import OrderedCollections

public struct Sampler: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var magFilter: Int?
    public var minFilter: Int?
    public var wrapS: Int?
    public var wrapT: Int?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        magFilter: Int? = nil,
        minFilter: Int? = nil,
        wrapS: Int? = nil,
        wrapT: Int? = nil
    ) {
        self.name = name
        self.magFilter = magFilter
        self.minFilter = minFilter
        self.wrapS = wrapS
        self.wrapT = wrapT
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, magFilter, minFilter, wrapS, wrapT, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        magFilter  = try c.decodeIfPresent(Int.self, forKey: .magFilter)
        minFilter  = try c.decodeIfPresent(Int.self, forKey: .minFilter)
        wrapS      = try c.decodeIfPresent(Int.self, forKey: .wrapS)
        wrapT      = try c.decodeIfPresent(Int.self, forKey: .wrapT)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(magFilter, forKey: .magFilter)
        try c.encodeIfPresent(minFilter, forKey: .minFilter)
        try c.encodeIfPresent(wrapS, forKey: .wrapS)
        try c.encodeIfPresent(wrapT, forKey: .wrapT)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
