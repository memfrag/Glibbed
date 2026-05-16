//
//  Scene.swift
//

import Foundation
import OrderedCollections

public struct Scene: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var nodes: [Int]?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1   // synthetic; assigned after decode

    public init(
        name: String? = nil,
        nodes: [Int]? = nil,
        extensions: JSONObject? = nil,
        extras: JSONValue? = nil
    ) {
        self.name = name
        self.nodes = nodes
        self.extensions = extensions
        self.extras = extras
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, nodes, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        nodes      = try c.decodeIfPresent([Int].self, forKey: .nodes)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(nodes, forKey: .nodes)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
