//
//  TreeIcons.swift
//

import Foundation

enum TreeIcons {

    static func icon(for kind: TreeNode.Kind) -> String {
        switch kind {
        case .group(let group):
            switch group {
            case .scenes:      return "film.stack"
            case .nodes:       return "point.3.filled.connected.trianglepath.dotted"
            case .meshes:      return "cube.transparent"
            case .materials:   return "paintpalette"
            case .textures:    return "photo.stack"
            case .images:      return "photo"
            case .samplers:    return "slider.horizontal.3"
            case .cameras:     return "camera"
            case .animations:  return "play.rectangle"
            case .skins:       return "figure.stand"
            case .accessors:   return "ruler"
            case .bufferViews: return "rectangle.split.3x1"
            case .buffers:     return "memorychip"
            case .extensions:  return "puzzlepiece.extension"
            }
        case .scene:           return "film"
        case .node:            return "circle.dotted"
        case .mesh:            return "cube"
        case .material:        return "drop.fill"
        case .texture:         return "photo"
        case .image:           return "photo.fill"
        case .sampler:         return "slider.horizontal.below.rectangle"
        case .camera:          return "camera.fill"
        case .accessor:        return "ruler.fill"
        case .bufferView:      return "rectangle.split.3x1.fill"
        case .buffer:          return "memorychip.fill"
        case .animation:       return "play.rectangle.fill"
        case .skin:            return "figure.stand"
        case .extensionEntry:  return "puzzlepiece.extension.fill"
        }
    }
}
