//
//  Image.swift
//

import Foundation
import OrderedCollections

public struct Image: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var uri: String?
    public var mimeType: String?
    public var bufferView: Int?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        uri: String? = nil,
        mimeType: String? = nil,
        bufferView: Int? = nil
    ) {
        self.name = name
        self.uri = uri
        self.mimeType = mimeType
        self.bufferView = bufferView
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, uri, mimeType, bufferView, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        uri        = try c.decodeIfPresent(String.self, forKey: .uri)
        mimeType   = try c.decodeIfPresent(String.self, forKey: .mimeType)
        bufferView = try c.decodeIfPresent(Int.self, forKey: .bufferView)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(uri, forKey: .uri)
        try c.encodeIfPresent(mimeType, forKey: .mimeType)
        try c.encodeIfPresent(bufferView, forKey: .bufferView)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}
