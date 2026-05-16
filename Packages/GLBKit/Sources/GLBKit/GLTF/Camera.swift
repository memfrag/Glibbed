//
//  Camera.swift
//

import Foundation
import OrderedCollections

public struct Camera: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var type: String   // "perspective" | "orthographic"
    public var perspective: Perspective?
    public var orthographic: Orthographic?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        type: String = "perspective",
        perspective: Perspective? = nil,
        orthographic: Orthographic? = nil
    ) {
        self.name = name
        self.type = type
        self.perspective = perspective
        self.orthographic = orthographic
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, type, perspective, orthographic, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name         = try c.decodeIfPresent(String.self, forKey: .name)
        type         = try c.decode(String.self, forKey: .type)
        perspective  = try c.decodeIfPresent(Perspective.self, forKey: .perspective)
        orthographic = try c.decodeIfPresent(Orthographic.self, forKey: .orthographic)
        extensions   = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras       = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encode(type, forKey: .type)
        try c.encodeIfPresent(perspective, forKey: .perspective)
        try c.encodeIfPresent(orthographic, forKey: .orthographic)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }

    public struct Perspective: Codable, Hashable, Sendable {
        public var aspectRatio: Double?
        public var yfov: Double
        public var zfar: Double?
        public var znear: Double

        public var extensions: JSONObject?
        public var extras: JSONValue?
        public var unknownFields: JSONObject = [:]

        public init(aspectRatio: Double? = nil, yfov: Double = 0, zfar: Double? = nil, znear: Double = 0) {
            self.aspectRatio = aspectRatio
            self.yfov = yfov
            self.zfar = zfar
            self.znear = znear
        }

        enum CodingKeys: String, CodingKey, CaseIterable {
            case aspectRatio, yfov, zfar, znear, extensions, extras
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            aspectRatio = try c.decodeIfPresent(Double.self, forKey: .aspectRatio)
            yfov        = try c.decode(Double.self, forKey: .yfov)
            zfar        = try c.decodeIfPresent(Double.self, forKey: .zfar)
            znear       = try c.decode(Double.self, forKey: .znear)
            extensions  = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
            extras      = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
            unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
        }

        public func encode(to encoder: Encoder) throws {
            try UnknownFields.encode(unknownFields, to: encoder)
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encodeIfPresent(aspectRatio, forKey: .aspectRatio)
            try c.encode(yfov, forKey: .yfov)
            try c.encodeIfPresent(zfar, forKey: .zfar)
            try c.encode(znear, forKey: .znear)
            try c.encodeIfPresent(extensions, forKey: .extensions)
            try c.encodeIfPresent(extras, forKey: .extras)
        }
    }

    public struct Orthographic: Codable, Hashable, Sendable {
        public var xmag: Double
        public var ymag: Double
        public var zfar: Double
        public var znear: Double

        public var extensions: JSONObject?
        public var extras: JSONValue?
        public var unknownFields: JSONObject = [:]

        public init(xmag: Double = 0, ymag: Double = 0, zfar: Double = 0, znear: Double = 0) {
            self.xmag = xmag
            self.ymag = ymag
            self.zfar = zfar
            self.znear = znear
        }

        enum CodingKeys: String, CodingKey, CaseIterable {
            case xmag, ymag, zfar, znear, extensions, extras
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            xmag       = try c.decode(Double.self, forKey: .xmag)
            ymag       = try c.decode(Double.self, forKey: .ymag)
            zfar       = try c.decode(Double.self, forKey: .zfar)
            znear      = try c.decode(Double.self, forKey: .znear)
            extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
            extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
            unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
        }

        public func encode(to encoder: Encoder) throws {
            try UnknownFields.encode(unknownFields, to: encoder)
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(xmag, forKey: .xmag)
            try c.encode(ymag, forKey: .ymag)
            try c.encode(zfar, forKey: .zfar)
            try c.encode(znear, forKey: .znear)
            try c.encodeIfPresent(extensions, forKey: .extensions)
            try c.encodeIfPresent(extras, forKey: .extras)
        }
    }
}
