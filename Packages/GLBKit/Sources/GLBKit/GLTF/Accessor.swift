//
//  Accessor.swift
//

import Foundation
import OrderedCollections

public struct Accessor: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var bufferView: Int?
    public var byteOffset: Int?
    public var componentType: Int
    public var normalized: Bool?
    public var count: Int
    public var type: String     // SCALAR, VEC2, VEC3, VEC4, MAT2, MAT3, MAT4
    public var max: [Double]?
    public var min: [Double]?
    public var sparse: Sparse?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        bufferView: Int? = nil,
        byteOffset: Int? = nil,
        componentType: Int = 0,
        normalized: Bool? = nil,
        count: Int = 0,
        type: String = "SCALAR",
        max: [Double]? = nil,
        min: [Double]? = nil,
        sparse: Sparse? = nil
    ) {
        self.name = name
        self.bufferView = bufferView
        self.byteOffset = byteOffset
        self.componentType = componentType
        self.normalized = normalized
        self.count = count
        self.type = type
        self.max = max
        self.min = min
        self.sparse = sparse
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, bufferView, byteOffset, componentType, normalized, count, type,
             max, min, sparse, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name          = try c.decodeIfPresent(String.self, forKey: .name)
        bufferView    = try c.decodeIfPresent(Int.self, forKey: .bufferView)
        byteOffset    = try c.decodeIfPresent(Int.self, forKey: .byteOffset)
        componentType = try c.decode(Int.self, forKey: .componentType)
        normalized    = try c.decodeIfPresent(Bool.self, forKey: .normalized)
        count         = try c.decode(Int.self, forKey: .count)
        type          = try c.decode(String.self, forKey: .type)
        max           = try c.decodeIfPresent([Double].self, forKey: .max)
        min           = try c.decodeIfPresent([Double].self, forKey: .min)
        sparse        = try c.decodeIfPresent(Sparse.self, forKey: .sparse)
        extensions    = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras        = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encodeIfPresent(bufferView, forKey: .bufferView)
        try c.encodeIfPresent(byteOffset, forKey: .byteOffset)
        try c.encode(componentType, forKey: .componentType)
        try c.encodeIfPresent(normalized, forKey: .normalized)
        try c.encode(count, forKey: .count)
        try c.encode(type, forKey: .type)
        try c.encodeIfPresent(max, forKey: .max)
        try c.encodeIfPresent(min, forKey: .min)
        try c.encodeIfPresent(sparse, forKey: .sparse)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }

    public struct Sparse: Codable, Hashable, Sendable {

        public var count: Int
        public var indices: Indices
        public var values: Values

        public var extensions: JSONObject?
        public var extras: JSONValue?
        public var unknownFields: JSONObject = [:]

        public init(count: Int = 0, indices: Indices = .init(), values: Values = .init()) {
            self.count = count
            self.indices = indices
            self.values = values
        }

        enum CodingKeys: String, CodingKey, CaseIterable {
            case count, indices, values, extensions, extras
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            count      = try c.decode(Int.self, forKey: .count)
            indices    = try c.decode(Indices.self, forKey: .indices)
            values     = try c.decode(Values.self, forKey: .values)
            extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
            extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
            unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
        }

        public func encode(to encoder: Encoder) throws {
            try UnknownFields.encode(unknownFields, to: encoder)
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(count, forKey: .count)
            try c.encode(indices, forKey: .indices)
            try c.encode(values, forKey: .values)
            try c.encodeIfPresent(extensions, forKey: .extensions)
            try c.encodeIfPresent(extras, forKey: .extras)
        }

        public struct Indices: Codable, Hashable, Sendable {

            public var bufferView: Int
            public var byteOffset: Int?
            public var componentType: Int

            public var extensions: JSONObject?
            public var extras: JSONValue?
            public var unknownFields: JSONObject = [:]

            public init(bufferView: Int = 0, byteOffset: Int? = nil, componentType: Int = 0) {
                self.bufferView = bufferView
                self.byteOffset = byteOffset
                self.componentType = componentType
            }

            enum CodingKeys: String, CodingKey, CaseIterable {
                case bufferView, byteOffset, componentType, extensions, extras
            }

            public init(from decoder: Decoder) throws {
                let c = try decoder.container(keyedBy: CodingKeys.self)
                bufferView    = try c.decode(Int.self, forKey: .bufferView)
                byteOffset    = try c.decodeIfPresent(Int.self, forKey: .byteOffset)
                componentType = try c.decode(Int.self, forKey: .componentType)
                extensions    = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
                extras        = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
                unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
            }

            public func encode(to encoder: Encoder) throws {
                try UnknownFields.encode(unknownFields, to: encoder)
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(bufferView, forKey: .bufferView)
                try c.encodeIfPresent(byteOffset, forKey: .byteOffset)
                try c.encode(componentType, forKey: .componentType)
                try c.encodeIfPresent(extensions, forKey: .extensions)
                try c.encodeIfPresent(extras, forKey: .extras)
            }
        }

        public struct Values: Codable, Hashable, Sendable {

            public var bufferView: Int
            public var byteOffset: Int?

            public var extensions: JSONObject?
            public var extras: JSONValue?
            public var unknownFields: JSONObject = [:]

            public init(bufferView: Int = 0, byteOffset: Int? = nil) {
                self.bufferView = bufferView
                self.byteOffset = byteOffset
            }

            enum CodingKeys: String, CodingKey, CaseIterable {
                case bufferView, byteOffset, extensions, extras
            }

            public init(from decoder: Decoder) throws {
                let c = try decoder.container(keyedBy: CodingKeys.self)
                bufferView    = try c.decode(Int.self, forKey: .bufferView)
                byteOffset    = try c.decodeIfPresent(Int.self, forKey: .byteOffset)
                extensions    = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
                extras        = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
                unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
            }

            public func encode(to encoder: Encoder) throws {
                try UnknownFields.encode(unknownFields, to: encoder)
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encode(bufferView, forKey: .bufferView)
                try c.encodeIfPresent(byteOffset, forKey: .byteOffset)
                try c.encodeIfPresent(extensions, forKey: .extensions)
                try c.encodeIfPresent(extras, forKey: .extras)
            }
        }
    }
}
