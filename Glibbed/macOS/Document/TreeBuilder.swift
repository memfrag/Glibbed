//
//  TreeBuilder.swift
//

import Foundation
import GLBKit

enum TreeBuilder {

    /// Build a sidebar tree from the parsed GLTF. When `filter` is non-empty, only
    /// nodes whose title matches (case-insensitive) and their ancestors are kept.
    static func build(from gltf: GLTF, filter: String) -> [TreeNode] {
        let lower = filter.lowercased()
        let unfiltered = buildAll(gltf)
        guard !lower.isEmpty else { return unfiltered }
        return filterTree(unfiltered, match: lower)
    }

    // MARK: - Unfiltered

    private static func buildAll(_ gltf: GLTF) -> [TreeNode] {
        var groups: [TreeNode] = []

        if let scenes = gltf.scenes, !scenes.isEmpty {
            let children = scenes.enumerated().map { i, scene in
                makeSceneSubtree(index: i, scene: scene, nodes: gltf.nodes ?? [])
            }
            groups.append(TreeNode(id: "scenes",
                                   kind: .group(.scenes),
                                   title: TreeNode.Group.scenes.title,
                                   children: children))
        }

        addIndexedGroup(.nodes, gltf.nodes,
                        title: { i, n in n.name ?? "Node \(i)" },
                        kind: TreeNode.Kind.node,
                        into: &groups)
        addIndexedGroup(.meshes, gltf.meshes,
                        title: { i, m in m.name ?? "Mesh \(i)" },
                        kind: TreeNode.Kind.mesh,
                        into: &groups)
        addIndexedGroup(.materials, gltf.materials,
                        title: { i, m in m.name ?? "Material \(i)" },
                        kind: TreeNode.Kind.material,
                        into: &groups)
        addIndexedGroup(.textures, gltf.textures,
                        title: { i, t in t.name ?? "Texture \(i)" },
                        kind: TreeNode.Kind.texture,
                        into: &groups)
        addIndexedGroup(.images, gltf.images,
                        title: { i, im in im.name ?? "Image \(i)" },
                        kind: TreeNode.Kind.image,
                        into: &groups)
        addIndexedGroup(.samplers, gltf.samplers,
                        title: { i, s in s.name ?? "Sampler \(i)" },
                        kind: TreeNode.Kind.sampler,
                        into: &groups)
        addIndexedGroup(.cameras, gltf.cameras,
                        title: { i, c in c.name ?? "Camera \(i)" },
                        kind: TreeNode.Kind.camera,
                        into: &groups)
        addIndexedGroup(.animations, gltf.animations,
                        title: { i, a in a.name ?? "Animation \(i)" },
                        kind: TreeNode.Kind.animation,
                        into: &groups)
        addIndexedGroup(.skins, gltf.skins,
                        title: { i, s in s.name ?? "Skin \(i)" },
                        kind: TreeNode.Kind.skin,
                        into: &groups)
        addIndexedGroup(.accessors, gltf.accessors,
                        title: { i, a in a.name ?? "Accessor \(i)" },
                        kind: TreeNode.Kind.accessor,
                        into: &groups)
        addIndexedGroup(.bufferViews, gltf.bufferViews,
                        title: { i, v in v.name ?? "BufferView \(i)" },
                        kind: TreeNode.Kind.bufferView,
                        into: &groups)
        addIndexedGroup(.buffers, gltf.buffers,
                        title: { i, b in b.name ?? "Buffer \(i)" },
                        kind: TreeNode.Kind.buffer,
                        into: &groups)

        if let ext = gltf.extensions, !ext.isEmpty {
            let children = Array(ext.keys).map { key in
                TreeNode(id: "extensions/\(key)",
                         kind: .extensionEntry(key),
                         title: key,
                         children: nil)
            }
            groups.append(TreeNode(id: "extensions",
                                   kind: .group(.extensions),
                                   title: TreeNode.Group.extensions.title,
                                   children: children))
        }

        return groups
    }

    private static func addIndexedGroup<T>(
        _ group: TreeNode.Group,
        _ items: [T]?,
        title: (Int, T) -> String,
        kind: (Int) -> TreeNode.Kind,
        into groups: inout [TreeNode]
    ) {
        guard let items, !items.isEmpty else { return }
        let children = items.enumerated().map { i, item in
            TreeNode(id: "\(group.rawValue)/\(i)",
                     kind: kind(i),
                     title: title(i, item),
                     children: nil)
        }
        groups.append(TreeNode(id: group.rawValue,
                               kind: .group(group),
                               title: group.title,
                               children: children))
    }

    private static func makeSceneSubtree(index: Int, scene: Scene, nodes: [Node]) -> TreeNode {
        let sceneId = "scenes/\(index)"
        let children: [TreeNode]?
        if let rootNodes = scene.nodes, !rootNodes.isEmpty {
            var visited: Set<Int> = []
            children = rootNodes.compactMap { ni in
                makeNodeSubtree(parentId: sceneId, nodeIndex: ni, nodes: nodes, visited: &visited)
            }
        } else {
            children = nil
        }
        return TreeNode(id: sceneId,
                        kind: .scene(index),
                        title: scene.name ?? "Scene \(index)",
                        children: children)
    }

    private static func makeNodeSubtree(
        parentId: String,
        nodeIndex: Int,
        nodes: [Node],
        visited: inout Set<Int>
    ) -> TreeNode? {
        guard nodeIndex >= 0, nodeIndex < nodes.count else { return nil }
        let id = "\(parentId)/nodes/\(nodeIndex)"
        if visited.contains(nodeIndex) {
            return TreeNode(id: id + "/cycle",
                            kind: .node(nodeIndex),
                            title: "\(nodes[nodeIndex].name ?? "Node \(nodeIndex)") (cycle)",
                            children: nil)
        }
        visited.insert(nodeIndex)
        defer { visited.remove(nodeIndex) }

        let node = nodes[nodeIndex]
        let children: [TreeNode]?
        if let childIndices = node.children, !childIndices.isEmpty {
            children = childIndices.compactMap { ci in
                makeNodeSubtree(parentId: id, nodeIndex: ci, nodes: nodes, visited: &visited)
            }
        } else {
            children = nil
        }
        return TreeNode(id: id,
                        kind: .node(nodeIndex),
                        title: node.name ?? "Node \(nodeIndex)",
                        children: children)
    }

    // MARK: - Filtering

    private static func filterTree(_ tree: [TreeNode], match: String) -> [TreeNode] {
        tree.compactMap { node in filterNode(node, match: match) }
    }

    private static func filterNode(_ node: TreeNode, match: String) -> TreeNode? {
        let selfMatches = node.title.lowercased().contains(match)
        let filteredChildren = node.children.map { children in
            children.compactMap { filterNode($0, match: match) }
        }
        if selfMatches {
            return node    // keep all descendants under a matching ancestor
        }
        if let kids = filteredChildren, !kids.isEmpty {
            var copy = node
            copy.children = kids
            return copy
        }
        return nil
    }
}
