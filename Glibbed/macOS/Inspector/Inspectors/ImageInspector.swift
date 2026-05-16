//
//  ImageInspector.swift
//

import SwiftUI
import AppKit
import GLBKit

struct ImageInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let image = document.file?.gltf.images?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Image \(index)").font(.headline)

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

                    Divider()
                    fieldRow("Name", value: image.name)
                    fieldRow("MIME type", value: image.mimeType)
                    fieldRow("URI", value: image.uri.map { uriDisplay($0) })
                    fieldRow("BufferView", value: image.bufferView.map(String.init))
                    if let bvIdx = image.bufferView,
                       let bv = document.file?.gltf.bufferViews?[safe: bvIdx] {
                        fieldRow("Size", value: "\(bv.byteLength) bytes")
                    }

                    extrasSection(extras: image.extras,
                                  extensions: image.extensions,
                                  unknown: image.unknownFields)
                }
                .padding(12)
            }
        } else {
            ContentUnavailableView("Image not found", systemImage: "questionmark.circle")
        }
    }

    private func uriDisplay(_ uri: String) -> String {
        if uri.hasPrefix("data:") {
            let prefix = uri.split(separator: ",", maxSplits: 1).first.map(String.init) ?? "data:"
            return "\(prefix), …"
        }
        return uri
    }
}
