//
//  HighlightStyle.swift
//

import Foundation

/// Visual style used to mark the currently-selected node/mesh in the 3D viewer.
public enum HighlightStyle: String, CaseIterable, Codable, Sendable {
    case none
    case outline
    case overlay
    case both

    public var displayName: String {
        switch self {
        case .none:    return "None"
        case .outline: return "Outline"
        case .overlay: return "Overlay"
        case .both:    return "Both"
        }
    }
}
