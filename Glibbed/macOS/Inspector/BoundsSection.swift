//
//  BoundsSection.swift
//

import SwiftUI

/// Compact display for an axis-aligned bounding box: Center, Size, Min, Max.
struct BoundsSection: View {

    let title: String
    let bounds: GeometryBounds

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            row("Center", bounds.center)
            row("Size",   bounds.size)
            row("Min",    bounds.min)
            row("Max",    bounds.max)
        }
    }

    private func row(_ label: String, _ v: SIMD3<Double>) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(format(v))
                .font(.system(.body, design: .monospaced))
        }
    }

    private func format(_ v: SIMD3<Double>) -> String {
        "[\(fmt(v.x)), \(fmt(v.y)), \(fmt(v.z))]"
    }

    private func fmt(_ d: Double) -> String {
        String(format: "%.3f", d)
    }
}
