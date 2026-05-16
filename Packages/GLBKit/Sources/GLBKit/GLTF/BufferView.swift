//
//  BufferView.swift
//

import Foundation
import OrderedCollections

public struct BufferView: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var buffer: Int
    public var byteOffset: Int?
    public var byteLength: Int
    public var byteStride: Int?
    public var target: Int?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        buffer: Int = 0,
        byteOffset: Int? = nil,
        byteLength: Int = 0,
        byteStride: Int? = nil,
        target: Int? = nil
    ) {
        self.name = name
        self.buffer = buffer
        self.byteOffset = byteOffset
        self.byteLength = byteLength
        self.byteStride = byteStride
        self.target = target
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, buffer, byteOffset, byteLength, byteStride, target, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        buffer     = try c.decode(Int.self, forKey: .buffer)
        byteOffset = try c.decodeIfPresent(Int.self, forKey: .byteOffset)
        byteLength = try c.decode(Int.self, forKey: .byteLength)
        byteStride = try c.decodeIfPresent(Int.self, forKey: .byteStride)
        target     = try c.decodeIfPresent(Int.self, forKey: .target)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encode(buffer, forKey: .buffer)
        try c.encodeIfPresent(byteOffset, forKey: .byteOffset)
        try c.encode(byteLength, forKey: .byteLength)
        try c.encodeIfPresent(byteStride, forKey: .byteStride)
        try c.encodeIfPresent(target, forKey: .target)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }

    /// Effective byte offset (defaults to 0 when absent per the glTF spec).
    public var effectiveByteOffset: Int { byteOffset ?? 0 }
}
