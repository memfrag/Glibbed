//
//  GarbageCollect.swift
//

import Foundation

/// Orphan detection + cascade removal across the glTF object graph.
///
/// Pruning happens in reverse-dependency order so a single pass suffices:
///
/// cameras → meshes → skins → materials → textures → images → samplers
///        → accessors → bufferViews → buffers
enum GarbageCollect {

    static func run(on gltf: inout GLTF) {
        pruneCameras(&gltf)
        pruneMeshes(&gltf)
        pruneSkins(&gltf)
        pruneMaterials(&gltf)
        pruneTextures(&gltf)
        pruneImages(&gltf)
        pruneSamplers(&gltf)
        pruneAccessors(&gltf)
        pruneBufferViews(&gltf)
        pruneBuffers(&gltf)
    }

    // MARK: Cameras (referenced by nodes only)

    private static func pruneCameras(_ gltf: inout GLTF) {
        guard let cameras = gltf.cameras, !cameras.isEmpty else { return }
        let used = Set((gltf.nodes ?? []).compactMap { $0.camera })
        let removed = (0 ..< cameras.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.cameras = cameras.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.cameras?.isEmpty == true { gltf.cameras = nil }
        // Remap references in nodes
        if var nodes = gltf.nodes {
            for i in nodes.indices {
                if let cam = nodes[i].camera, let new = Reindex.remap(cam, removing: removed) {
                    nodes[i].camera = new
                } else {
                    nodes[i].camera = nil
                }
            }
            gltf.nodes = nodes
        }
    }

    // MARK: Meshes (referenced by nodes only)

    private static func pruneMeshes(_ gltf: inout GLTF) {
        guard let meshes = gltf.meshes, !meshes.isEmpty else { return }
        let used = Set((gltf.nodes ?? []).compactMap { $0.mesh })
        let removed = (0 ..< meshes.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.meshes = meshes.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.meshes?.isEmpty == true { gltf.meshes = nil }
        if var nodes = gltf.nodes {
            for i in nodes.indices {
                if let m = nodes[i].mesh, let new = Reindex.remap(m, removing: removed) {
                    nodes[i].mesh = new
                } else {
                    nodes[i].mesh = nil
                }
            }
            gltf.nodes = nodes
        }
    }

    // MARK: Skins (referenced by nodes only)

    private static func pruneSkins(_ gltf: inout GLTF) {
        guard let skins = gltf.skins, !skins.isEmpty else { return }
        let used = Set((gltf.nodes ?? []).compactMap { $0.skin })
        let removed = (0 ..< skins.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.skins = skins.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.skins?.isEmpty == true { gltf.skins = nil }
        if var nodes = gltf.nodes {
            for i in nodes.indices {
                if let s = nodes[i].skin, let new = Reindex.remap(s, removing: removed) {
                    nodes[i].skin = new
                } else {
                    nodes[i].skin = nil
                }
            }
            gltf.nodes = nodes
        }
    }

    // MARK: Materials (referenced by mesh primitives)

    private static func pruneMaterials(_ gltf: inout GLTF) {
        guard let materials = gltf.materials, !materials.isEmpty else { return }
        var used: Set<Int> = []
        for mesh in gltf.meshes ?? [] {
            for prim in mesh.primitives {
                if let m = prim.material { used.insert(m) }
            }
        }
        let removed = (0 ..< materials.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.materials = materials.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.materials?.isEmpty == true { gltf.materials = nil }
        if var meshes = gltf.meshes {
            for i in meshes.indices {
                for j in meshes[i].primitives.indices {
                    if let m = meshes[i].primitives[j].material,
                       let new = Reindex.remap(m, removing: removed) {
                        meshes[i].primitives[j].material = new
                    } else if meshes[i].primitives[j].material != nil {
                        meshes[i].primitives[j].material = nil
                    }
                }
            }
            gltf.meshes = meshes
        }
    }

    // MARK: Textures (referenced by materials' TextureInfo / NormalTextureInfo / OcclusionTextureInfo)

    private static func pruneTextures(_ gltf: inout GLTF) {
        guard let textures = gltf.textures, !textures.isEmpty else { return }
        var used: Set<Int> = []
        for material in gltf.materials ?? [] {
            collectTextureRefs(material, into: &used)
        }
        let removed = (0 ..< textures.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.textures = textures.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.textures?.isEmpty == true { gltf.textures = nil }
        if var materials = gltf.materials {
            for i in materials.indices {
                remapTextureRefs(&materials[i], removed: removed)
            }
            gltf.materials = materials
        }
    }

    private static func collectTextureRefs(_ m: Material, into used: inout Set<Int>) {
        if let pbr = m.pbrMetallicRoughness {
            if let t = pbr.baseColorTexture { used.insert(t.index) }
            if let t = pbr.metallicRoughnessTexture { used.insert(t.index) }
        }
        if let t = m.normalTexture { used.insert(t.index) }
        if let t = m.occlusionTexture { used.insert(t.index) }
        if let t = m.emissiveTexture { used.insert(t.index) }
    }

    private static func remapTextureRefs(_ m: inout Material, removed: [Int]) {
        func clamp(_ idx: Int) -> Int? { Reindex.remap(idx, removing: removed) }
        if var pbr = m.pbrMetallicRoughness {
            if let t = pbr.baseColorTexture, let new = clamp(t.index) {
                pbr.baseColorTexture?.index = new
            } else if pbr.baseColorTexture != nil { pbr.baseColorTexture = nil }
            if let t = pbr.metallicRoughnessTexture, let new = clamp(t.index) {
                pbr.metallicRoughnessTexture?.index = new
            } else if pbr.metallicRoughnessTexture != nil { pbr.metallicRoughnessTexture = nil }
            m.pbrMetallicRoughness = pbr
        }
        if let t = m.normalTexture, let new = clamp(t.index) {
            m.normalTexture?.index = new
        } else if m.normalTexture != nil { m.normalTexture = nil }
        if let t = m.occlusionTexture, let new = clamp(t.index) {
            m.occlusionTexture?.index = new
        } else if m.occlusionTexture != nil { m.occlusionTexture = nil }
        if let t = m.emissiveTexture, let new = clamp(t.index) {
            m.emissiveTexture?.index = new
        } else if m.emissiveTexture != nil { m.emissiveTexture = nil }
    }

    // MARK: Images (referenced by textures.source)

    private static func pruneImages(_ gltf: inout GLTF) {
        guard let images = gltf.images, !images.isEmpty else { return }
        let used = Set((gltf.textures ?? []).compactMap { $0.source })
        let removed = (0 ..< images.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.images = images.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.images?.isEmpty == true { gltf.images = nil }
        if var textures = gltf.textures {
            for i in textures.indices {
                if let s = textures[i].source, let new = Reindex.remap(s, removing: removed) {
                    textures[i].source = new
                } else if textures[i].source != nil {
                    textures[i].source = nil
                }
            }
            gltf.textures = textures
        }
    }

    // MARK: Samplers (referenced by textures.sampler)

    private static func pruneSamplers(_ gltf: inout GLTF) {
        guard let samplers = gltf.samplers, !samplers.isEmpty else { return }
        let used = Set((gltf.textures ?? []).compactMap { $0.sampler })
        let removed = (0 ..< samplers.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.samplers = samplers.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.samplers?.isEmpty == true { gltf.samplers = nil }
        if var textures = gltf.textures {
            for i in textures.indices {
                if let s = textures[i].sampler, let new = Reindex.remap(s, removing: removed) {
                    textures[i].sampler = new
                } else if textures[i].sampler != nil {
                    textures[i].sampler = nil
                }
            }
            gltf.textures = textures
        }
    }

    // MARK: Accessors (referenced by primitives, animations, skins)

    private static func pruneAccessors(_ gltf: inout GLTF) {
        guard let accessors = gltf.accessors, !accessors.isEmpty else { return }
        var used: Set<Int> = []
        for mesh in gltf.meshes ?? [] {
            for prim in mesh.primitives {
                for (_, accessorIdx) in prim.attributes { used.insert(accessorIdx) }
                if let i = prim.indices { used.insert(i) }
                if let targets = prim.targets {
                    for target in targets {
                        for (_, accessorIdx) in target { used.insert(accessorIdx) }
                    }
                }
            }
        }
        for animation in gltf.animations ?? [] {
            for sampler in animation.samplers {
                used.insert(sampler.input); used.insert(sampler.output)
            }
        }
        for skin in gltf.skins ?? [] {
            if let i = skin.inverseBindMatrices { used.insert(i) }
        }

        let removed = (0 ..< accessors.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.accessors = accessors.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.accessors?.isEmpty == true { gltf.accessors = nil }

        if var meshes = gltf.meshes {
            for i in meshes.indices {
                for j in meshes[i].primitives.indices {
                    for (k, idx) in meshes[i].primitives[j].attributes {
                        if let new = Reindex.remap(idx, removing: removed) {
                            meshes[i].primitives[j].attributes[k] = new
                        } else {
                            meshes[i].primitives[j].attributes.removeValue(forKey: k)
                        }
                    }
                    if let idx = meshes[i].primitives[j].indices,
                       let new = Reindex.remap(idx, removing: removed) {
                        meshes[i].primitives[j].indices = new
                    } else if meshes[i].primitives[j].indices != nil {
                        meshes[i].primitives[j].indices = nil
                    }
                    if var targets = meshes[i].primitives[j].targets {
                        for t in targets.indices {
                            for (k, idx) in targets[t] {
                                if let new = Reindex.remap(idx, removing: removed) {
                                    targets[t][k] = new
                                } else {
                                    targets[t].removeValue(forKey: k)
                                }
                            }
                        }
                        meshes[i].primitives[j].targets = targets
                    }
                }
            }
            gltf.meshes = meshes
        }
        if var animations = gltf.animations {
            for i in animations.indices {
                for j in animations[i].samplers.indices {
                    if let newIn = Reindex.remap(animations[i].samplers[j].input, removing: removed) {
                        animations[i].samplers[j].input = newIn
                    }
                    if let newOut = Reindex.remap(animations[i].samplers[j].output, removing: removed) {
                        animations[i].samplers[j].output = newOut
                    }
                }
            }
            gltf.animations = animations
        }
        if var skins = gltf.skins {
            for i in skins.indices {
                if let idx = skins[i].inverseBindMatrices,
                   let new = Reindex.remap(idx, removing: removed) {
                    skins[i].inverseBindMatrices = new
                } else if skins[i].inverseBindMatrices != nil {
                    skins[i].inverseBindMatrices = nil
                }
            }
            gltf.skins = skins
        }
    }

    // MARK: BufferViews (referenced by accessors and images)

    private static func pruneBufferViews(_ gltf: inout GLTF) {
        guard let bufferViews = gltf.bufferViews, !bufferViews.isEmpty else { return }
        var used: Set<Int> = []
        for accessor in gltf.accessors ?? [] {
            if let bv = accessor.bufferView { used.insert(bv) }
            if let sparse = accessor.sparse {
                used.insert(sparse.indices.bufferView)
                used.insert(sparse.values.bufferView)
            }
        }
        for image in gltf.images ?? [] {
            if let bv = image.bufferView { used.insert(bv) }
        }
        let removed = (0 ..< bufferViews.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.bufferViews = bufferViews.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.bufferViews?.isEmpty == true { gltf.bufferViews = nil }

        if var accessors = gltf.accessors {
            for i in accessors.indices {
                if let bv = accessors[i].bufferView, let new = Reindex.remap(bv, removing: removed) {
                    accessors[i].bufferView = new
                } else if accessors[i].bufferView != nil {
                    accessors[i].bufferView = nil
                }
                if var sparse = accessors[i].sparse {
                    if let new = Reindex.remap(sparse.indices.bufferView, removing: removed) {
                        sparse.indices.bufferView = new
                    }
                    if let new = Reindex.remap(sparse.values.bufferView, removing: removed) {
                        sparse.values.bufferView = new
                    }
                    accessors[i].sparse = sparse
                }
            }
            gltf.accessors = accessors
        }
        if var images = gltf.images {
            for i in images.indices {
                if let bv = images[i].bufferView, let new = Reindex.remap(bv, removing: removed) {
                    images[i].bufferView = new
                } else if images[i].bufferView != nil {
                    images[i].bufferView = nil
                }
            }
            gltf.images = images
        }
    }

    // MARK: Buffers (referenced by bufferViews)

    private static func pruneBuffers(_ gltf: inout GLTF) {
        guard let buffers = gltf.buffers, !buffers.isEmpty else { return }
        let used = Set((gltf.bufferViews ?? []).map { $0.buffer })
        let removed = (0 ..< buffers.count).filter { !used.contains($0) }
        guard !removed.isEmpty else { return }
        gltf.buffers = buffers.enumerated().filter { !removed.contains($0.offset) }.map { $0.element }
        if gltf.buffers?.isEmpty == true { gltf.buffers = nil }
        if var bufferViews = gltf.bufferViews {
            for i in bufferViews.indices {
                if let new = Reindex.remap(bufferViews[i].buffer, removing: removed) {
                    bufferViews[i].buffer = new
                }
            }
            gltf.bufferViews = bufferViews
        }
    }
}
