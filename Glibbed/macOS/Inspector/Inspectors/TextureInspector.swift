//
//  TextureInspector.swift
//

import SwiftUI
import AppKit
import GLBKit

struct TextureInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let texture = document.file?.gltf.textures?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Texture \(index)").font(.headline)

                    if let imageIdx = texture.source,
                       let image = document.file?.gltf.images?[safe: imageIdx] {
                        let nsImage = ImagePreview.nsImage(for: image, in: document.file)
                        if let nsImage {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(.background.opacity(0.5))
                                SwiftUI.Image(nsImage: nsImage)
                                    .resizable()
                                    .interpolation(.medium)
                                    .aspectRatio(contentMode: .fit)
                                    .frame(maxWidth: .infinity)
                                    .frame(maxHeight: 280)
                                    .padding(8)
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(.separator, lineWidth: 1)
                            )
                            fieldRow("Dimensions",
                                     value: "\(Int(nsImage.size.width)) × \(Int(nsImage.size.height))")
                        } else {
                            Text("(no preview available)")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("(no source image)")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }

                    Divider()
                    fieldRow("Name", value: texture.name)
                    fieldRow("Source image", value: texture.source.map { "Image \($0)" })
                    fieldRow("Sampler", value: texture.sampler.map { "Sampler \($0)" })

                    extrasSection(extras: texture.extras,
                                  extensions: texture.extensions,
                                  unknown: texture.unknownFields)
                }
                .padding(12)
            }
        } else {
            ContentUnavailableView("Texture not found", systemImage: "questionmark.circle")
        }
    }
}
