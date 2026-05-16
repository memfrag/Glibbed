//
//  GLTF.swift
//

import Foundation
import OrderedCollections

public struct GLTF: Codable, Sendable {

    public var asset: Asset
    public var scene: Int?
    public var scenes: [Scene]?
    public var nodes: [Node]?
    public var meshes: [Mesh]?
    public var materials: [Material]?
    public var textures: [Texture]?
    public var images: [Image]?
    public var samplers: [Sampler]?
    public var cameras: [Camera]?
    public var buffers: [Buffer]?
    public var bufferViews: [BufferView]?
    public var accessors: [Accessor]?
    public var animations: [Animation]?
    public var skins: [Skin]?
    public var extensionsUsed: [String]?
    public var extensionsRequired: [String]?

    public var extensions: JSONObject?
    public var extras: JSONValue?
    public var unknownFields: JSONObject = [:]

    public init(
        asset: Asset = .init(),
        scene: Int? = nil,
        scenes: [Scene]? = nil,
        nodes: [Node]? = nil,
        meshes: [Mesh]? = nil,
        materials: [Material]? = nil,
        textures: [Texture]? = nil,
        images: [Image]? = nil,
        samplers: [Sampler]? = nil,
        cameras: [Camera]? = nil,
        buffers: [Buffer]? = nil,
        bufferViews: [BufferView]? = nil,
        accessors: [Accessor]? = nil,
        animations: [Animation]? = nil,
        skins: [Skin]? = nil,
        extensionsUsed: [String]? = nil,
        extensionsRequired: [String]? = nil
    ) {
        self.asset = asset
        self.scene = scene
        self.scenes = scenes
        self.nodes = nodes
        self.meshes = meshes
        self.materials = materials
        self.textures = textures
        self.images = images
        self.samplers = samplers
        self.cameras = cameras
        self.buffers = buffers
        self.bufferViews = bufferViews
        self.accessors = accessors
        self.animations = animations
        self.skins = skins
        self.extensionsUsed = extensionsUsed
        self.extensionsRequired = extensionsRequired
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case asset, scene, scenes, nodes, meshes, materials, textures, images,
             samplers, cameras, buffers, bufferViews, accessors, animations, skins,
             extensionsUsed, extensionsRequired, extensions, extras
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        asset              = try c.decode(Asset.self, forKey: .asset)
        scene              = try c.decodeIfPresent(Int.self, forKey: .scene)
        scenes             = try c.decodeIfPresent([Scene].self, forKey: .scenes)
        nodes              = try c.decodeIfPresent([Node].self, forKey: .nodes)
        meshes             = try c.decodeIfPresent([Mesh].self, forKey: .meshes)
        materials          = try c.decodeIfPresent([Material].self, forKey: .materials)
        textures           = try c.decodeIfPresent([Texture].self, forKey: .textures)
        images             = try c.decodeIfPresent([Image].self, forKey: .images)
        samplers           = try c.decodeIfPresent([Sampler].self, forKey: .samplers)
        cameras            = try c.decodeIfPresent([Camera].self, forKey: .cameras)
        buffers            = try c.decodeIfPresent([Buffer].self, forKey: .buffers)
        bufferViews        = try c.decodeIfPresent([BufferView].self, forKey: .bufferViews)
        accessors          = try c.decodeIfPresent([Accessor].self, forKey: .accessors)
        animations         = try c.decodeIfPresent([Animation].self, forKey: .animations)
        skins              = try c.decodeIfPresent([Skin].self, forKey: .skins)
        extensionsUsed     = try c.decodeIfPresent([String].self, forKey: .extensionsUsed)
        extensionsRequired = try c.decodeIfPresent([String].self, forKey: .extensionsRequired)
        extensions         = try c.decodeIfPresent(JSONObject.self, forKey: .extensions)
        extras             = try c.decodeIfPresent(JSONValue.self, forKey: .extras)
        unknownFields = try UnknownFields.decode(from: decoder, knownKeys: CodingKeys.self)
    }

    public func encode(to encoder: Encoder) throws {
        try UnknownFields.encode(unknownFields, to: encoder)
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(asset, forKey: .asset)
        try c.encodeIfPresent(scene, forKey: .scene)
        try c.encodeIfPresent(scenes, forKey: .scenes)
        try c.encodeIfPresent(nodes, forKey: .nodes)
        try c.encodeIfPresent(meshes, forKey: .meshes)
        try c.encodeIfPresent(materials, forKey: .materials)
        try c.encodeIfPresent(textures, forKey: .textures)
        try c.encodeIfPresent(images, forKey: .images)
        try c.encodeIfPresent(samplers, forKey: .samplers)
        try c.encodeIfPresent(cameras, forKey: .cameras)
        try c.encodeIfPresent(buffers, forKey: .buffers)
        try c.encodeIfPresent(bufferViews, forKey: .bufferViews)
        try c.encodeIfPresent(accessors, forKey: .accessors)
        try c.encodeIfPresent(animations, forKey: .animations)
        try c.encodeIfPresent(skins, forKey: .skins)
        try c.encodeIfPresent(extensionsUsed, forKey: .extensionsUsed)
        try c.encodeIfPresent(extensionsRequired, forKey: .extensionsRequired)
        try c.encodeIfPresent(extensions, forKey: .extensions)
        try c.encodeIfPresent(extras, forKey: .extras)
    }
}

extension GLTF {
    /// Walks each typed array and stamps `id = arrayOffset` so SwiftUI gets stable identities.
    mutating func stampIDs() {
        if var scenes { for i in scenes.indices { scenes[i].id = i }; self.scenes = scenes }
        if var nodes { for i in nodes.indices { nodes[i].id = i }; self.nodes = nodes }
        if var meshes { for i in meshes.indices { meshes[i].id = i }; self.meshes = meshes }
        if var materials { for i in materials.indices { materials[i].id = i }; self.materials = materials }
        if var textures { for i in textures.indices { textures[i].id = i }; self.textures = textures }
        if var images { for i in images.indices { images[i].id = i }; self.images = images }
        if var samplers { for i in samplers.indices { samplers[i].id = i }; self.samplers = samplers }
        if var cameras { for i in cameras.indices { cameras[i].id = i }; self.cameras = cameras }
        if var buffers { for i in buffers.indices { buffers[i].id = i }; self.buffers = buffers }
        if var bufferViews { for i in bufferViews.indices { bufferViews[i].id = i }; self.bufferViews = bufferViews }
        if var accessors { for i in accessors.indices { accessors[i].id = i }; self.accessors = accessors }
        if var animations { for i in animations.indices { animations[i].id = i }; self.animations = animations }
        if var skins { for i in skins.indices { skins[i].id = i }; self.skins = skins }
    }
}
