//
//  AnimationInspector.swift
//

import SwiftUI
import GLBKit

struct AnimationInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let animation = document.file?.gltf.animations?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Animation \(index)").font(.headline)
                    RenameField(placeholder: "Name", value: animation.name) { name in
                        document.renameAnimation(at: index, to: name)
                    }
                    Divider()
                    fieldRow("Channels", value: "\(animation.channels.count)")
                    fieldRow("Samplers", value: "\(animation.samplers.count)")
                    ForEach(Array(animation.channels.enumerated()), id: \.offset) { i, ch in
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Channel \(i)").font(.caption).foregroundStyle(.secondary)
                            fieldRow("  sampler", value: "\(ch.sampler)")
                            fieldRow("  target.node", value: ch.target.node.map(String.init))
                            fieldRow("  target.path", value: ch.target.path)
                        }
                    }
                    extrasSection(extras: animation.extras,
                                  extensions: animation.extensions,
                                  unknown: animation.unknownFields)
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeAnimation(at: index)
                } label: {
                    Label("Remove Animation", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Animation not found", systemImage: "questionmark.circle")
        }
    }
}
