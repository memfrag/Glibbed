//
//  Mesh.swift
//

import Foundation
import OrderedCollections

public struct Mesh: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var primitives: [Primitive]
    public var weights: [Double]?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        primitives: [Primitive] = [],
        weights: [Double]? = nil
    ) {
        self.name = name
        self.primitives = primitives
        self.weights = weights
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, primitives, weights, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        primitives = try c.decode([Primitive].self, forKey: .primitives)
        weights    = try c.decodeIfPresent([Double].self, forKey: .weights)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encode(primitives, forKey: .primitives)
        try c.encodeIfPresent(weights, forKey: .weights)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}

public struct Primitive: Codable, Hashable, Sendable {

    public var attributes: [String: Int]
    public var indices: Int?
    public var material: Int?
    public var mode: Int?
    public var targets: [[String: Int]]?

    // (attributes/targets use plain Swift dicts so they encode as JSON objects.
    // glTF doesn't depend on attribute key order.)

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(
        attributes: [String: Int] = [:],
        indices: Int? = nil,
        material: Int? = nil,
        mode: Int? = nil,
        targets: [[String: Int]]? = nil
    ) {
        self.attributes = attributes
        self.indices = indices
        self.material = material
        self.mode = mode
        self.targets = targets
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case attributes, indices, material, mode, targets, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        attributes = try c.decode([String: Int].self, forKey: .attributes)
        indices    = try c.decodeIfPresent(Int.self, forKey: .indices)
        material   = try c.decodeIfPresent(Int.self, forKey: .material)
        mode       = try c.decodeIfPresent(Int.self, forKey: .mode)
        targets    = try c.decodeIfPresent([[String: Int]].self, forKey: .targets)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(attributes, forKey: .attributes)
        try c.encodeIfPresent(indices, forKey: .indices)
        try c.encodeIfPresent(material, forKey: .material)
        try c.encodeIfPresent(mode, forKey: .mode)
        try c.encodeIfPresent(targets, forKey: .targets)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
