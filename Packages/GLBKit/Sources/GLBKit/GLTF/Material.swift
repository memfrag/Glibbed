//
//  Material.swift
//

import Foundation
import OrderedCollections

public struct Material: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var pbrMetallicRoughness: PBRMetallicRoughness?
    public var normalTexture: NormalTextureInfo?
    public var occlusionTexture: OcclusionTextureInfo?
    public var emissiveTexture: TextureInfo?
    public var emissiveFactor: [Double]?
    public var alphaMode: String?
    public var alphaCutoff: Double?
    public var doubleSided: Bool?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        pbrMetallicRoughness: PBRMetallicRoughness? = nil,
        normalTexture: NormalTextureInfo? = nil,
        occlusionTexture: OcclusionTextureInfo? = nil,
        emissiveTexture: TextureInfo? = nil,
        emissiveFactor: [Double]? = nil,
        alphaMode: String? = nil,
        alphaCutoff: Double? = nil,
        doubleSided: Bool? = nil
    ) {
        self.name = name
        self.pbrMetallicRoughness = pbrMetallicRoughness
        self.normalTexture = normalTexture
        self.occlusionTexture = occlusionTexture
        self.emissiveTexture = emissiveTexture
        self.emissiveFactor = emissiveFactor
        self.alphaMode = alphaMode
        self.alphaCutoff = alphaCutoff
        self.doubleSided = doubleSided
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, pbrMetallicRoughness, normalTexture, occlusionTexture,
             emissiveTexture, emissiveFactor, alphaMode, alphaCutoff, doubleSided,
             extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name                 = try c.decodeIfPresent(String.self, forKey: .name)
        pbrMetallicRoughness = try c.decodeIfPresent(PBRMetallicRoughness.self, forKey: .pbrMetallicRoughness)
        normalTexture        = try c.decodeIfPresent(NormalTextureInfo.self, forKey: .normalTexture)
        occlusionTexture     = try c.decodeIfPresent(OcclusionTextureInfo.self, forKey: .occlusionTexture)
        emissiveTexture      = try c.decodeIfPresent(TextureInfo.self, forKey: .emissiveTexture)
        emissiveFactor       = try c.decodeIfPresent([Double].self, forKey: .emissiveFactor)
        alphaMode            = try c.decodeIfPresent(String.self, forKey: .alphaMode)
        alphaCutoff          = try c.decodeIfPresent(Double.self, forKey: .alphaCutoff)
        doubleSided          = try c.decodeIfPresent(Bool.self, forKey: .doubleSided)
        extensions           = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras               = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(pbrMetallicRoughness, forKey: .pbrMetallicRoughness)
        try c.encodeIfPresent(normalTexture, forKey: .normalTexture)
        try c.encodeIfPresent(occlusionTexture, forKey: .occlusionTexture)
        try c.encodeIfPresent(emissiveTexture, forKey: .emissiveTexture)
        try c.encodeIfPresent(emissiveFactor, forKey: .emissiveFactor)
        try c.encodeIfPresent(alphaMode, forKey: .alphaMode)
        try c.encodeIfPresent(alphaCutoff, forKey: .alphaCutoff)
        try c.encodeIfPresent(doubleSided, forKey: .doubleSided)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}

public struct PBRMetallicRoughness: Codable, Hashable, Sendable {

    public var baseColorFactor: [Double]?
    public var baseColorTexture: TextureInfo?
    public var metallicFactor: Double?
    public var roughnessFactor: Double?
    public var metallicRoughnessTexture: TextureInfo?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(
        baseColorFactor: [Double]? = nil,
        baseColorTexture: TextureInfo? = nil,
        metallicFactor: Double? = nil,
        roughnessFactor: Double? = nil,
        metallicRoughnessTexture: TextureInfo? = nil
    ) {
        self.baseColorFactor = baseColorFactor
        self.baseColorTexture = baseColorTexture
        self.metallicFactor = metallicFactor
        self.roughnessFactor = roughnessFactor
        self.metallicRoughnessTexture = metallicRoughnessTexture
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case baseColorFactor, baseColorTexture, metallicFactor, roughnessFactor,
             metallicRoughnessTexture, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        baseColorFactor          = try c.decodeIfPresent([Double].self, forKey: .baseColorFactor)
        baseColorTexture         = try c.decodeIfPresent(TextureInfo.self, forKey: .baseColorTexture)
        metallicFactor           = try c.decodeIfPresent(Double.self, forKey: .metallicFactor)
        roughnessFactor          = try c.decodeIfPresent(Double.self, forKey: .roughnessFactor)
        metallicRoughnessTexture = try c.decodeIfPresent(TextureInfo.self, forKey: .metallicRoughnessTexture)
        extensions               = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras                   = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(baseColorFactor, forKey: .baseColorFactor)
        try c.encodeIfPresent(baseColorTexture, forKey: .baseColorTexture)
        try c.encodeIfPresent(metallicFactor, forKey: .metallicFactor)
        try c.encodeIfPresent(roughnessFactor, forKey: .roughnessFactor)
        try c.encodeIfPresent(metallicRoughnessTexture, forKey: .metallicRoughnessTexture)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}

public struct TextureInfo: Codable, Hashable, Sendable {

    public var index: Int
    public var texCoord: Int?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(index: Int, texCoord: Int? = nil) {
        self.index = index
        self.texCoord = texCoord
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case index, texCoord, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        index      = try c.decode(Int.self, forKey: .index)
        texCoord   = try c.decodeIfPresent(Int.self, forKey: .texCoord)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(index, forKey: .index)
        try c.encodeIfPresent(texCoord, forKey: .texCoord)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}

public struct NormalTextureInfo: Codable, Hashable, Sendable {

    public var index: Int
    public var texCoord: Int?
    public var scale: Double?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(index: Int, texCoord: Int? = nil, scale: Double? = nil) {
        self.index = index
        self.texCoord = texCoord
        self.scale = scale
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case index, texCoord, scale, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        index      = try c.decode(Int.self, forKey: .index)
        texCoord   = try c.decodeIfPresent(Int.self, forKey: .texCoord)
        scale      = try c.decodeIfPresent(Double.self, forKey: .scale)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(index, forKey: .index)
        try c.encodeIfPresent(texCoord, forKey: .texCoord)
        try c.encodeIfPresent(scale, forKey: .scale)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}

public struct OcclusionTextureInfo: Codable, Hashable, Sendable {

    public var index: Int
    public var texCoord: Int?
    public var strength: Double?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(index: Int, texCoord: Int? = nil, strength: Double? = nil) {
        self.index = index
        self.texCoord = texCoord
        self.strength = strength
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case index, texCoord, strength, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        index      = try c.decode(Int.self, forKey: .index)
        texCoord   = try c.decodeIfPresent(Int.self, forKey: .texCoord)
        strength   = try c.decodeIfPresent(Double.self, forKey: .strength)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(index, forKey: .index)
        try c.encodeIfPresent(texCoord, forKey: .texCoord)
        try c.encodeIfPresent(strength, forKey: .strength)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
