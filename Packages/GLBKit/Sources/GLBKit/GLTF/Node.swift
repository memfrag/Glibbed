//
//  Node.swift
//

import Foundation
import OrderedCollections

public struct Node: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var camera: Int?
    public var children: [Int]?
    public var skin: Int?
    public var matrix: [Double]?
    public var mesh: Int?
    public var rotation: [Double]?
    public var scale: [Double]?
    public var translation: [Double]?
    public var weights: [Double]?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        camera: Int? = nil,
        children: [Int]? = nil,
        skin: Int? = nil,
        matrix: [Double]? = nil,
        mesh: Int? = nil,
        rotation: [Double]? = nil,
        scale: [Double]? = nil,
        translation: [Double]? = nil,
        weights: [Double]? = nil
    ) {
        self.name = name
        self.camera = camera
        self.children = children
        self.skin = skin
        self.matrix = matrix
        self.mesh = mesh
        self.rotation = rotation
        self.scale = scale
        self.translation = translation
        self.weights = weights
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, camera, children, skin, matrix, mesh,
             rotation, scale, translation, weights, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name        = try c.decodeIfPresent(String.self,   forKey: .name)
        camera      = try c.decodeIfPresent(Int.self,      forKey: .camera)
        children    = try c.decodeIfPresent([Int].self,    forKey: .children)
        skin        = try c.decodeIfPresent(Int.self,      forKey: .skin)
        matrix      = try c.decodeIfPresent([Double].self, forKey: .matrix)
        mesh        = try c.decodeIfPresent(Int.self,      forKey: .mesh)
        rotation    = try c.decodeIfPresent([Double].self, forKey: .rotation)
        scale       = try c.decodeIfPresent([Double].self, forKey: .scale)
        translation = try c.decodeIfPresent([Double].self, forKey: .translation)
        weights     = try c.decodeIfPresent([Double].self, forKey: .weights)
        extensions  = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras      = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(camera, forKey: .camera)
        try c.encodeIfPresent(children, forKey: .children)
        try c.encodeIfPresent(skin, forKey: .skin)
        try c.encodeIfPresent(matrix, forKey: .matrix)
        try c.encodeIfPresent(mesh, forKey: .mesh)
        try c.encodeIfPresent(rotation, forKey: .rotation)
        try c.encodeIfPresent(scale, forKey: .scale)
        try c.encodeIfPresent(translation, forKey: .translation)
        try c.encodeIfPresent(weights, forKey: .weights)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
