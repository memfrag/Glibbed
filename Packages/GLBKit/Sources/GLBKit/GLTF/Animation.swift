//
//  Animation.swift
//

import Foundation
import OrderedCollections

public struct Animation: Codable, Hashable, Identifiable, Sendable {

    public var name: String?
    public var channels: [Channel]
    public var samplers: [Sampler]

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public var id: Int = -1

    public init(
        name: String? = nil,
        channels: [Channel] = [],
        samplers: [Sampler] = []
    ) {
        self.name = name
        self.channels = channels
        self.samplers = samplers
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case name, channels, samplers, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name       = try c.decodeIfPresent(String.self, forKey: .name)
        channels   = try c.decode([Channel].self, forKey: .channels)
        samplers   = try c.decode([Sampler].self, forKey: .samplers)
        extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(name, forKey: .name)
        try c.encode(channels, forKey: .channels)
        try c.encode(samplers, forKey: .samplers)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }

    public struct Channel: Codable, Hashable, Sendable {

        public var sampler: Int
        public var target: Target

        public var extensions: JSONObject?
        public var extras: JSONValue?
        public var unknownFields: JSONObject = [:]

        public init(sampler: Int = 0, target: Target = .init()) {
            self.sampler = sampler
            self.target = target
        }

        enum CodingKeys: String, CodingKey, CaseIterable {
            case sampler, target, extensions, extras
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            sampler    = try c.decode(Int.self, forKey: .sampler)
            target     = try c.decode(Target.self, forKey: .target)
            extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
            extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
            unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
        }

        public func encode(to encoder: Encoder) throws {
            try UnknownFields.encode(unknownFields, to: encoder)
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(sampler, forKey: .sampler)
            try c.encode(target, forKey: .target)
            try c.encodeIfPresent(extensions, forKey: .extensions)
            try c.encodeIfPresent(extras, forKey: .extras)
        }

        public struct Target: Codable, Hashable, Sendable {

            public var node: Int?
            public var path: String

            public var extensions: JSONObject?
            public var extras: JSONValue?
            public var unknownFields: JSONObject = [:]

            public init(node: Int? = nil, path: String = "translation") {
                self.node = node
                self.path = path
            }

            enum CodingKeys: String, CodingKey, CaseIterable {
                case node, path, extensions, extras
            }

            public init(from decoder: Decoder) throws {
                let c = try decoder.container(keyedBy: CodingKeys.self)
                node       = try c.decodeIfPresent(Int.self, forKey: .node)
                path       = try c.decode(String.self, forKey: .path)
                extensions = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
                extras     = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
                unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
            }

            public func encode(to encoder: Encoder) throws {
                try UnknownFields.encode(unknownFields, to: encoder)
                var c = encoder.container(keyedBy: CodingKeys.self)
                try c.encodeIfPresent(node, forKey: .node)
                try c.encode(path, forKey: .path)
                try c.encodeIfPresent(extensions, forKey: .extensions)
                try c.encodeIfPresent(extras, forKey: .extras)
            }
        }
    }

    public struct Sampler: Codable, Hashable, Sendable {

        public var input: Int
        public var interpolation: String?
        public var output: Int

        public var extensions: JSONObject?
        public var extras: JSONValue?
        public var unknownFields: JSONObject = [:]

        public init(input: Int = 0, interpolation: String? = nil, output: Int = 0) {
            self.input = input
            self.interpolation = interpolation
            self.output = output
        }

        enum CodingKeys: String, CodingKey, CaseIterable {
            case input, interpolation, output, extensions, extras
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            input         = try c.decode(Int.self, forKey: .input)
            interpolation = try c.decodeIfPresent(String.self, forKey: .interpolation)
            output        = try c.decode(Int.self, forKey: .output)
            extensions    = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
            extras        = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
            unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
        }

        public func encode(to encoder: Encoder) throws {
            try UnknownFields.encode(unknownFields, to: encoder)
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(input, forKey: .input)
            try c.encodeIfPresent(interpolation, forKey: .interpolation)
            try c.encode(output, forKey: .output)
            try c.encodeIfPresent(extensions, forKey: .extensions)
            try c.encodeIfPresent(extras, forKey: .extras)
        }
    }
}
