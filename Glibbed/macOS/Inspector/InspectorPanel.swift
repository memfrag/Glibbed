//
//  InspectorPanel.swift
//

import SwiftUI
import GLBKit

struct InspectorPanel: View {

    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let selection = document.selection,
           let kind = TreeNode.decodeKind(from: selection),
           document.file != nil {
            switch kind {
            case .scene(let i):     SceneInspector(index: i)
            case .node(let i):      NodeInspector(index: i)
            case .mesh(let i):      MeshInspector(index: i)
            case .material(let i):  MaterialInspector(index: i)
            case .camera(let i):    CameraInspector(index: i)
            case .animation(let i): AnimationInspector(index: i)
            case .skin(let i):      SkinInspector(index: i)
            case .image(let i):     ImageInspector(index: i)
            case .texture(let i):   TextureInspector(index: i)
            default:                GenericInspector(kind: kind)
            }
        } else {
            ContentUnavailableView("No selection", systemImage: "cube.transparent")
        }
    }
}
