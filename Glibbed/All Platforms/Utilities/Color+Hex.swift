//
//  Color+Hex.swift
//

import SwiftUI
import AppKit

extension Color {

    /// Initialise from a `#RRGGBB` / `RRGGBB` hex string. Returns black on bad input.
    init(hex: String) {
        let trimmed = hex.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: trimmed).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8)  & 0xFF) / 255
        let b = Double(rgb         & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    /// Convert to a `#RRGGBB` hex string in sRGB. Returns nil if conversion fails.
    func toHex() -> String? {
        guard let cg = NSColor(self).usingColorSpace(.sRGB)?.cgColor,
              let comps = cg.components, comps.count >= 3 else { return nil }
        let r = Int((comps[0] * 255).rounded())
        let g = Int((comps[1] * 255).rounded())
        let b = Int((comps[2] * 255).rounded())
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
