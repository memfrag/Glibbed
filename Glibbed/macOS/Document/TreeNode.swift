//
//  TreeNode.swift
//

import Foundation

/// A node in the sidebar's outline tree. IDs are stable strings encoding the
/// logical position so that `OutlineGroup` selection survives tree rebuilds.
struct TreeNode: Identifiable, Hashable {

    enum Kind: Hashable {
        case group(Group)
        case scene(Int)
        case node(Int)
        case mesh(Int)
        case material(Int)
        case texture(Int)
        case image(Int)
        case sampler(Int)
        case camera(Int)
        case accessor(Int)
        case bufferView(Int)
        case buffer(Int)
        case animation(Int)
        case skin(Int)
        case extensionEntry(String)
    }

    enum Group: String, CaseIterable, Hashable {
        case scenes, nodes, meshes, materials, textures, images, samplers,
             cameras, animations, skins, accessors, bufferViews, buffers, extensions

        var title: String {
            switch self {
            case .scenes:      return "Scenes"
            case .nodes:       return "Nodes"
            case .meshes:      return "Meshes"
            case .materials:   return "Materials"
            case .textures:    return "Textures"
            case .images:      return "Images"
            case .samplers:    return "Samplers"
            case .cameras:     return "Cameras"
            case .animations:  return "Animations"
            case .skins:       return "Skins"
            case .accessors:   return "Accessors"
            case .bufferViews: return "Buffer Views"
            case .buffers:     return "Buffers"
            case .extensions:  return "Extensions"
            }
        }
    }

    let id: String
    let kind: Kind
    let title: String
    var children: [TreeNode]?
}

extension TreeNode {

    /// Recover the `Kind` from a tree-node ID string. Used by the inspector to
    /// react to the currently-selected `OutlineGroup` row.
    static func decodeKind(from id: String) -> Kind? {
        let parts = id.split(separator: "/").map(String.init)
        // Examples:
        //   "scenes" → .group(.scenes)
        //   "scenes/0" → .scene(0)
        //   "scenes/0/nodes/3" → .node(3)
        //   "extensions/KHR_xxx" → .extensionEntry("KHR_xxx")
        guard let first = parts.first else { return nil }
        if parts.count == 1, let g = Group(rawValue: first) {
            return .group(g)
        }
        // Last (category, index) pair determines the kind. For "scenes/0/nodes/3"
        // we want .node(3); for "scenes/0" we want .scene(0).
        // Walk pairs of (category, value) from the start.
        var i = 0
        var lastKind: Kind?
        while i + 1 < parts.count {
            let category = parts[i]
            let value = parts[i + 1]
            if category == "extensions" {
                lastKind = .extensionEntry(value)
            } else if let idx = Int(value) {
                switch category {
                case "scenes":      lastKind = .scene(idx)
                case "nodes":       lastKind = .node(idx)
                case "meshes":      lastKind = .mesh(idx)
                case "materials":   lastKind = .material(idx)
                case "textures":    lastKind = .texture(idx)
                case "images":      lastKind = .image(idx)
                case "samplers":    lastKind = .sampler(idx)
                case "cameras":     lastKind = .camera(idx)
                case "accessors":   lastKind = .accessor(idx)
                case "bufferViews": lastKind = .bufferView(idx)
                case "buffers":     lastKind = .buffer(idx)
                case "animations":  lastKind = .animation(idx)
                case "skins":       lastKind = .skin(idx)
                default: break
                }
            }
            i += 2
        }
        return lastKind
    }
}
