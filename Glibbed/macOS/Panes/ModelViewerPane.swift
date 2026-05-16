//
//  ModelViewerPane.swift
//

import SwiftUI
import GLBKit

struct ModelViewerPane: View {

    @Environment(GLBDocument.self) private var document
    @Environment(AppSettings.self) private var settings

    var body: some View {
        Pane {
            ModelViewerWebView(
                revision: document.modelRevision,
                msaa: settings.viewerMSAAEnabled,
                wireframe: settings.viewerWireframe,
                boundingBox: settings.viewerBoundingBox,
                backgroundHex: settings.viewerBackgroundCustom
                                ? settings.viewerBackgroundHex
                                : "",        // empty → JS restores default
                highlightStyle: settings.viewerHighlightStyle.rawValue,
                highlightOverlayHex: settings.viewerHighlightOverlayHex,
                highlightOverlayOpacity: settings.viewerHighlightOverlayOpacity,
                highlightOutlineHex: settings.viewerHighlightOutlineHex,
                highlightTargetsJSON: highlightTargetsJSON,
                bytesSnapshot: document.bytesSnapshot,
                onPick: { name in
                    handlePick(name: name)
                }    // nil → clear selection; non-nil → toggle
            )
            .edgesIgnoringSafeArea(.all)
        }
    }

    // MARK: - Highlight payload

    /// Builds a JSON array of `{index, name}` objects describing every glTF node
    /// that should be highlighted given the current sidebar selection. Returns
    /// an empty array when the user has disabled selection highlighting.
    private var highlightTargetsJSON: String {
        guard settings.viewerHighlightStyle != .none else { return "[]" }
        let indices = highlightNodeIndices
        guard !indices.isEmpty, let file = document.file else { return "[]" }
        let nodes = file.gltf.nodes ?? []
        let payload: [[String: Any]] = indices.compactMap { i in
            guard nodes.indices.contains(i) else { return nil }
            return ["index": i, "name": nodes[i].name ?? "node\(i)"]
        }
        guard let data = try? JSONSerialization.data(withJSONObject: payload, options: []),
              let str = String(data: data, encoding: .utf8) else { return "[]" }
        return str
    }

    private var highlightNodeIndices: [Int] {
        guard let id = document.selection,
              let kind = TreeNode.decodeKind(from: id),
              let file = document.file else { return [] }
        switch kind {
        case .node(let i):
            return [i]
        case .mesh(let meshIdx):
            return (file.gltf.nodes ?? []).enumerated()
                .filter { $0.element.mesh == meshIdx }
                .map(\.offset)
        case .material(let matIdx):
            return nodeIndicesUsingMaterial(matIdx, in: file)
        case .texture(let texIdx):
            return nodeIndicesUsingTexture(texIdx, in: file)
        default:
            return []
        }
    }

    private func nodeIndicesUsingMaterial(_ materialIdx: Int, in file: GLBFile) -> [Int] {
        guard let meshes = file.gltf.meshes else { return [] }
        let meshIndices = Set(
            meshes.enumerated()
                .filter { _, m in m.primitives.contains(where: { $0.material == materialIdx }) }
                .map(\.offset)
        )
        guard !meshIndices.isEmpty else { return [] }
        return (file.gltf.nodes ?? []).enumerated()
            .filter { _, n in n.mesh.map(meshIndices.contains) ?? false }
            .map(\.offset)
    }

    private func nodeIndicesUsingTexture(_ textureIdx: Int, in file: GLBFile) -> [Int] {
        guard let materials = file.gltf.materials else { return [] }
        return materials.enumerated()
            .filter { _, m in materialReferencesTexture(m, textureIdx) }
            .flatMap { nodeIndicesUsingMaterial($0.offset, in: file) }
    }

    private func materialReferencesTexture(_ m: GLBKit.Material, _ idx: Int) -> Bool {
        if let pbr = m.pbrMetallicRoughness {
            if pbr.baseColorTexture?.index == idx { return true }
            if pbr.metallicRoughnessTexture?.index == idx { return true }
        }
        if m.normalTexture?.index == idx { return true }
        if m.occlusionTexture?.index == idx { return true }
        if m.emissiveTexture?.index == idx { return true }
        return false
    }

    // MARK: - Pick (incoming)

    private func handlePick(name: String?) {
        guard let name else {
            document.selection = nil
            return
        }
        guard let file = document.file, let nodes = file.gltf.nodes else { return }
        let targetIndex: Int? = {
            if let i = nodes.firstIndex(where: { $0.name == name }) { return i }
            if name.hasPrefix("node"), let i = Int(name.dropFirst(4)),
               nodes.indices.contains(i) { return i }
            return nil
        }()
        guard let i = targetIndex else { return }
        let newSelection = sidebarPath(forNodeIndex: i, in: file)
        // Click the already-selected node again to toggle off.
        document.selection = (document.selection == newSelection) ? nil : newSelection
    }

    /// Walks the scene graph(s) to find the row ID for `nodeIdx` inside its scene
    /// hierarchy (e.g. `"scenes/0/nodes/3/nodes/4"`). The default scene is searched
    /// first. Falls back to the flat `"nodes/N"` path if the node isn't reachable
    /// from any scene.
    private func sidebarPath(forNodeIndex nodeIdx: Int, in file: GLBFile) -> String {
        guard let scenes = file.gltf.scenes else { return "nodes/\(nodeIdx)" }
        let nodes = file.gltf.nodes ?? []
        let searchOrder: [Int] = {
            var order = Array(scenes.indices)
            if let def = file.gltf.scene, order.contains(def) {
                order.removeAll(where: { $0 == def })
                order.insert(def, at: 0)
            }
            return order
        }()
        for sceneIdx in searchOrder {
            let basePath = "scenes/\(sceneIdx)"
            for root in scenes[sceneIdx].nodes ?? [] {
                if let path = findNodePath(target: nodeIdx, current: root,
                                           parentPath: basePath, nodes: nodes,
                                           visited: []) {
                    return path
                }
            }
        }
        return "nodes/\(nodeIdx)"
    }

    private func findNodePath(
        target: Int,
        current: Int,
        parentPath: String,
        nodes: [GLBKit.Node],
        visited: Set<Int>
    ) -> String? {
        guard !visited.contains(current),
              nodes.indices.contains(current) else { return nil }
        let path = "\(parentPath)/nodes/\(current)"
        if current == target { return path }
        var next = visited
        next.insert(current)
        for child in nodes[current].children ?? [] {
            if let p = findNodePath(target: target, current: child,
                                    parentPath: path, nodes: nodes, visited: next) {
                return p
            }
        }
        return nil
    }
}
