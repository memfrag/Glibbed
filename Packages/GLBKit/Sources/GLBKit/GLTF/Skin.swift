//
//  Skin.swift
//

import Foundation
import OrderedCollections

public struct Skin: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var inverseBindMatrices: Int?
    public var skeleton: Int?
    public var joints: [Int]

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        inverseBindMatrices: Int? = nil,
        skeleton: Int? = nil,
        joints: [Int] = []
    ) {
        self.name = name
        self.inverseBindMatrices = inverseBindMatrices
        self.skeleton = skeleton
        self.joints = joints
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, inverseBindMatrices, skeleton, joints, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name                = try c.decodeIfPresent(String.self, forKey: .name)
        inverseBindMatrices = try c.decodeIfPresent(Int.self, forKey: .inverseBindMatrices)
        skeleton            = try c.decodeIfPresent(Int.self, forKey: .skeleton)
        joints              = try c.decode([Int].self, forKey: .joints)
        extensions          = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras              = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(inverseBindMatrices, forKey: .inverseBindMatrices)
        try c.encodeIfPresent(skeleton, forKey: .skeleton)
        try c.encode(joints, forKey: .joints)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
