//
//  GLBFile+Editing.swift
//

import Foundation

public extension GLBFile {

    // MARK: - Remove

    mutating func removeNode(at index: Int) throws {
        guard let nodes = gltf.nodes, index >= 0, index < nodes.count else {
            throw GLBError.invalidIndex(category: "node", index: index)
        }
        // Cleanup references to this node across the model.
        if var scenes = gltf.scenes {
            for i in scenes.indices {
                if var ns = scenes[i].nodes {
                    Reindex.remap(&ns, removing: index)
                    scenes[i].nodes = ns
                }
            }
            gltf.scenes = scenes
        }
        if var nodesCopy = gltf.nodes {
            for i in nodesCopy.indices {
                if var children = nodesCopy[i].children {
                    Reindex.remap(&children, removing: index)
                    nodesCopy[i].children = children.isEmpty ? nil : children
                }
            }
            gltf.nodes = nodesCopy
        }
        if var skins = gltf.skins {
            for i in skins.indices {
                Reindex.remap(&skins[i].joints, removing: index)
                if let skel = skins[i].skeleton {
                    skins[i].skeleton = Reindex.remap(skel, removing: index)
                }
            }
            gltf.skins = skins
        }
        if var animations = gltf.animations {
            for ai in animations.indices {
                animations[ai].channels.removeAll(where: { $0.target.node == index })
                for ci in animations[ai].channels.indices {
                    if let n = animations[ai].channels[ci].target.node {
                        animations[ai].channels[ci].target.node = Reindex.remap(n, removing: index)
                    }
                }
            }
            gltf.animations = animations
        }

        gltf.nodes?.remove(at: index)
        if gltf.nodes?.isEmpty == true { gltf.nodes = nil }

        dropEmptyAnimations()
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    mutating func removeScene(at index: Int) throws {
        guard let scenes = gltf.scenes, index >= 0, index < scenes.count else {
            throw GLBError.invalidIndex(category: "scene", index: index)
        }
        gltf.scenes?.remove(at: index)
        if gltf.scenes?.isEmpty == true { gltf.scenes = nil }
        // Update default scene pointer.
        if let current = gltf.scene {
            if current == index {
                gltf.scene = (gltf.scenes?.isEmpty == false) ? 0 : nil
            } else if current > index {
                gltf.scene = current - 1
            }
        }
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    mutating func removeMesh(at index: Int) throws {
        guard let meshes = gltf.meshes, index >= 0, index < meshes.count else {
            throw GLBError.invalidIndex(category: "mesh", index: index)
        }
        if var nodes = gltf.nodes {
            for i in nodes.indices {
                if let m = nodes[i].mesh {
                    nodes[i].mesh = Reindex.remap(m, removing: index)
                }
            }
            gltf.nodes = nodes
        }
        gltf.meshes?.remove(at: index)
        if gltf.meshes?.isEmpty == true { gltf.meshes = nil }
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    mutating func removeMaterial(at index: Int) throws {
        guard let materials = gltf.materials, index >= 0, index < materials.count else {
            throw GLBError.invalidIndex(category: "material", index: index)
        }
        if var meshes = gltf.meshes {
            for i in meshes.indices {
                for j in meshes[i].primitives.indices {
                    if let m = meshes[i].primitives[j].material {
                        meshes[i].primitives[j].material = Reindex.remap(m, removing: index)
                    }
                }
            }
            gltf.meshes = meshes
        }
        gltf.materials?.remove(at: index)
        if gltf.materials?.isEmpty == true { gltf.materials = nil }
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    mutating func removeCamera(at index: Int) throws {
        guard let cameras = gltf.cameras, index >= 0, index < cameras.count else {
            throw GLBError.invalidIndex(category: "camera", index: index)
        }
        if var nodes = gltf.nodes {
            for i in nodes.indices {
                if let c = nodes[i].camera {
                    nodes[i].camera = Reindex.remap(c, removing: index)
                }
            }
            gltf.nodes = nodes
        }
        gltf.cameras?.remove(at: index)
        if gltf.cameras?.isEmpty == true { gltf.cameras = nil }
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    mutating func removeAnimation(at index: Int) throws {
        guard let animations = gltf.animations, index >= 0, index < animations.count else {
            throw GLBError.invalidIndex(category: "animation", index: index)
        }
        gltf.animations?.remove(at: index)
        if gltf.animations?.isEmpty == true { gltf.animations = nil }
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    mutating func removeSkin(at index: Int) throws {
        guard let skins = gltf.skins, index >= 0, index < skins.count else {
            throw GLBError.invalidIndex(category: "skin", index: index)
        }
        if var nodes = gltf.nodes {
            for i in nodes.indices {
                if let s = nodes[i].skin {
                    nodes[i].skin = Reindex.remap(s, removing: index)
                }
            }
            gltf.nodes = nodes
        }
        gltf.skins?.remove(at: index)
        if gltf.skins?.isEmpty == true { gltf.skins = nil }
        GarbageCollect.run(on: &gltf)
        BINCompactor.run(on: &self)
        gltf.stampIDs()
    }

    // MARK: - Rename

    mutating func renameScene(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.scenes, index: index, category: "scene")
    }

    mutating func renameNode(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.nodes, index: index, category: "node")
    }

    mutating func renameMesh(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.meshes, index: index, category: "mesh")
    }

    mutating func renameMaterial(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.materials, index: index, category: "material")
    }

    mutating func renameCamera(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.cameras, index: index, category: "camera")
    }

    mutating func renameAnimation(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.animations, index: index, category: "animation")
    }

    mutating func renameSkin(at index: Int, to name: String?) throws {
        try setName(name, in: \GLTF.skins, index: index, category: "skin")
    }

    // MARK: - Internals

    /// Drop any animation whose channel list is now empty (per glTF spec, an animation
    /// MUST have ≥1 channel). Their input/output accessors become orphans and will be
    /// reclaimed by `GarbageCollect`.
    private mutating func dropEmptyAnimations() {
        guard var animations = gltf.animations else { return }
        animations.removeAll(where: { $0.channels.isEmpty })
        gltf.animations = animations.isEmpty ? nil : animations
    }
}

// MARK: - Generic rename helper

private extension GLBFile {

    mutating func setName<T: NamedItem>(
        _ name: String?,
        in keyPath: WritableKeyPath<GLTF, [T]?>,
        index: Int,
        category: String
    ) throws {
        guard var array = gltf[keyPath: keyPath], index >= 0, index < array.count else {
            throw GLBError.invalidIndex(category: category, index: index)
        }
        array[index].name = name
        gltf[keyPath: keyPath] = array
    }
}

/// Items that have a `name` property — used by the generic rename helper.
protocol NamedItem {
    var name: String? { get set }
}

extension Scene: NamedItem {}
extension Node: NamedItem {}
extension Mesh: NamedItem {}
extension Material: NamedItem {}
extension Camera: NamedItem {}
extension Animation: NamedItem {}
extension Skin: NamedItem {}
