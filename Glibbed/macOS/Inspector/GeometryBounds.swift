//
//  GeometryBounds.swift
//

import Foundation
import simd
import GLBKit

/// Axis-aligned bounding box. All values in the same coordinate space as their
/// source (local for mesh bounds; world for node bounds).
struct GeometryBounds: Equatable {
    let min: SIMD3<Double>
    let max: SIMD3<Double>

    var size: SIMD3<Double> { max - self.min }
    var center: SIMD3<Double> { (self.min + max) * 0.5 }
}

// MARK: - Local bounds (mesh)

enum MeshBoundsCalculator {

    /// Union AABB of all primitives' POSITION accessor min/max, in the mesh's
    /// local coordinate space.
    static func localBounds(of mesh: GLBKit.Mesh, in gltf: GLTF) -> GeometryBounds? {
        var lo = SIMD3<Double>(repeating: .infinity)
        var hi = SIMD3<Double>(repeating: -.infinity)
        var any = false
        for prim in mesh.primitives {
            guard let posIdx = prim.attributes["POSITION"],
                  let accessors = gltf.accessors,
                  accessors.indices.contains(posIdx) else { continue }
            let a = accessors[posIdx]
            guard let aMin = a.min, aMin.count >= 3,
                  let aMax = a.max, aMax.count >= 3 else { continue }
            lo = simd_min(lo, SIMD3(aMin[0], aMin[1], aMin[2]))
            hi = simd_max(hi, SIMD3(aMax[0], aMax[1], aMax[2]))
            any = true
        }
        return any ? GeometryBounds(min: lo, max: hi) : nil
    }
}

// MARK: - World bounds (node subtree)

enum NodeBoundsCalculator {

    /// World-space AABB of the subtree rooted at `nodeIndex`: walks the scene
    /// graph to find an ancestor chain, composes world transforms, transforms
    /// each descendant mesh's local corners, and tracks the global min/max.
    /// Returns nil if no geometry is reachable from this node.
    static func worldBounds(forNodeIndex nodeIndex: Int, in file: GLBFile) -> GeometryBounds? {
        let nodes = file.gltf.nodes ?? []
        guard nodes.indices.contains(nodeIndex) else { return nil }
        let ancestorChain = findAncestorChain(forNodeIndex: nodeIndex, in: file) ?? []
        let parentMatrix = composeWorldMatrix(for: ancestorChain, in: nodes)

        var lo = SIMD3<Double>(repeating: .infinity)
        var hi = SIMD3<Double>(repeating: -.infinity)
        var any = false
        accumulate(nodeIndex: nodeIndex,
                   parentMatrix: parentMatrix,
                   nodes: nodes, gltf: file.gltf,
                   visited: [], lo: &lo, hi: &hi, any: &any)
        return any ? GeometryBounds(min: lo, max: hi) : nil
    }

    // MARK: Internals

    /// DFS the scene graph to find the ancestor chain (excluding `nodeIndex`
    /// itself) leading to a scene root. Searches the default scene first.
    private static func findAncestorChain(forNodeIndex target: Int, in file: GLBFile) -> [Int]? {
        guard let scenes = file.gltf.scenes else { return [] }
        let nodes = file.gltf.nodes ?? []
        let order: [Int] = {
            var ord = Array(scenes.indices)
            if let def = file.gltf.scene, ord.contains(def) {
                ord.removeAll(where: { $0 == def })
                ord.insert(def, at: 0)
            }
            return ord
        }()
        for sIdx in order {
            for root in scenes[sIdx].nodes ?? [] {
                if let chain = searchChain(target: target, from: root,
                                           nodes: nodes, visited: []) {
                    // chain is root → … → parent of target. Excludes target.
                    return chain
                }
            }
        }
        return []
    }

    private static func searchChain(
        target: Int, from current: Int,
        nodes: [GLBKit.Node], visited: Set<Int>
    ) -> [Int]? {
        guard !visited.contains(current), nodes.indices.contains(current) else { return nil }
        if current == target { return [] }            // empty: target is current
        var next = visited; next.insert(current)
        for c in nodes[current].children ?? [] {
            if let sub = searchChain(target: target, from: c, nodes: nodes, visited: next) {
                return [current] + sub
            }
        }
        return nil
    }

    private static func composeWorldMatrix(for chain: [Int], in nodes: [GLBKit.Node]) -> simd_double4x4 {
        var m = matrix_identity_double4x4
        for idx in chain {
            guard nodes.indices.contains(idx) else { continue }
            m = m * localMatrix(of: nodes[idx])
        }
        return m
    }

    private static func localMatrix(of node: GLBKit.Node) -> simd_double4x4 {
        if let m = node.matrix, m.count >= 16 {
            // glTF matrix is column-major
            let c0 = SIMD4<Double>(m[0],  m[1],  m[2],  m[3])
            let c1 = SIMD4<Double>(m[4],  m[5],  m[6],  m[7])
            let c2 = SIMD4<Double>(m[8],  m[9],  m[10], m[11])
            let c3 = SIMD4<Double>(m[12], m[13], m[14], m[15])
            return simd_double4x4(columns: (c0, c1, c2, c3))
        }
        // TRS = T * R * S
        let t = node.translation.flatMap { v -> SIMD3<Double>? in
            v.count >= 3 ? SIMD3(v[0], v[1], v[2]) : nil
        } ?? .zero
        let s = node.scale.flatMap { v -> SIMD3<Double>? in
            v.count >= 3 ? SIMD3(v[0], v[1], v[2]) : nil
        } ?? SIMD3(repeating: 1)
        let q: simd_quatd
        if let r = node.rotation, r.count >= 4 {
            q = simd_quatd(ix: r[0], iy: r[1], iz: r[2], r: r[3])
        } else {
            q = simd_quatd(ix: 0, iy: 0, iz: 0, r: 1)
        }
        let rotation = simd_double4x4(q)
        let scale = simd_double4x4(diagonal: SIMD4(s.x, s.y, s.z, 1))
        var translation = matrix_identity_double4x4
        translation.columns.3 = SIMD4(t.x, t.y, t.z, 1)
        return translation * rotation * scale
    }

    private static func accumulate(
        nodeIndex: Int,
        parentMatrix: simd_double4x4,
        nodes: [GLBKit.Node],
        gltf: GLTF,
        visited: Set<Int>,
        lo: inout SIMD3<Double>,
        hi: inout SIMD3<Double>,
        any: inout Bool
    ) {
        guard !visited.contains(nodeIndex), nodes.indices.contains(nodeIndex) else { return }
        var next = visited; next.insert(nodeIndex)
        let node = nodes[nodeIndex]
        let world = parentMatrix * localMatrix(of: node)
        // This node's own mesh
        if let meshIdx = node.mesh,
           let meshes = gltf.meshes,
           meshes.indices.contains(meshIdx) {
            if let local = MeshBoundsCalculator.localBounds(of: meshes[meshIdx], in: gltf) {
                accumulate(localBounds: local, world: world, lo: &lo, hi: &hi)
                any = true
            }
        }
        // Recurse children
        for c in node.children ?? [] {
            accumulate(nodeIndex: c, parentMatrix: world,
                       nodes: nodes, gltf: gltf,
                       visited: next, lo: &lo, hi: &hi, any: &any)
        }
    }

    private static func accumulate(
        localBounds: GeometryBounds,
        world: simd_double4x4,
        lo: inout SIMD3<Double>,
        hi: inout SIMD3<Double>
    ) {
        // Transform the 8 corners of the local AABB by the world matrix and
        // track world-space min/max of the result.
        let lb = localBounds.min, ub = localBounds.max
        let corners: [SIMD3<Double>] = [
            SIMD3(lb.x, lb.y, lb.z), SIMD3(ub.x, lb.y, lb.z),
            SIMD3(lb.x, ub.y, lb.z), SIMD3(ub.x, ub.y, lb.z),
            SIMD3(lb.x, lb.y, ub.z), SIMD3(ub.x, lb.y, ub.z),
            SIMD3(lb.x, ub.y, ub.z), SIMD3(ub.x, ub.y, ub.z),
        ]
        for c in corners {
            let p = world * SIMD4(c.x, c.y, c.z, 1)
            let w = SIMD3(p.x, p.y, p.z)
            lo = simd_min(lo, w)
            hi = simd_max(hi, w)
        }
    }
}
