//
//  Asset.swift
//

import Foundation
import OrderedCollections

public struct Asset: Codable, Hashable, Sendable {

    public var version: String
    public var minVersion: String?
    public var generator: String?
    public var copyright: String?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(
        version: String = "2.0",
        minVersion: String? = nil,
        generator: String? = nil,
        copyright: String? = nil,
        extensions: JSONObject? = nil,
        extras: JSONValue? = nil
    ) {
        self.version = version
        self.minVersion = minVersion
        self.generator = generator
        self.copyright = copyright
        self.extensions = extensions
        self.extras = extras
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case version, minVersion, generator, copyright, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        version    = try c.decode(String.self, forKey: .version)
        minVersion = try c.decodeIfPresent(String.self, forKey: .minVersion)
        generator  = try c.decodeIfPresent(String.self, forKey: .generator)
        copyright  = try c.decodeIfPresent(String.self, forKey: .copyright)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(version, forKey: .version)
        try c.encodeIfPresent(minVersion, forKey: .minVersion)
        try c.encodeIfPresent(generator, forKey: .generator)
        try c.encodeIfPresent(copyright, forKey: .copyright)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
