//
//  ImagePreview.swift
//

import SwiftUI
import AppKit
import GLBKit

/// Resolves a glTF `Image` to an `NSImage`, pulling bytes from either the GLB's
/// embedded BIN chunk (via `bufferView`) or a `data:` URI. External `http(s)`
/// URIs are not fetched.
enum ImagePreview {

    static func nsImage(for image: GLBKit.Image, in file: GLBFile?) -> NSImage? {
        guard let file else { return nil }
        if let bvIdx = image.bufferView,
           let bv = file.gltf.bufferViews?[safe: bvIdx],
           let bin = file.bin {
            let start = bv.effectiveByteOffset
            let end = start + bv.byteLength
            guard start >= 0, end <= bin.count, start < end else { return nil }
            return NSImage(data: bin.subdata(in: start ..< end))
        }
        if let uri = image.uri, uri.hasPrefix("data:"),
           let commaIdx = uri.firstIndex(of: ",") {
            let header = uri[..<commaIdx]
            let payload = String(uri[uri.index(after: commaIdx)...])
            if header.contains("base64"), let data = Data(base64Encoded: payload) {
                return NSImage(data: data)
            }
        }
        return nil
    }

    /// Resolves a texture index to the underlying glTF Image, if any.
    static func image(forTextureIndex index: Int, in file: GLBFile?) -> GLBKit.Image? {
        guard let textures = file?.gltf.textures,
              index >= 0, index < textures.count,
              let source = textures[index].source,
              let images = file?.gltf.images,
              source >= 0, source < images.count else { return nil }
        return images[source]
    }
}

/// Small square thumbnail that resolves a glTF image (optionally via a texture
/// index) and renders it, or a placeholder if the bytes can't be decoded. Click
/// to pop up a larger preview.
struct GLBImageThumbnail: View {

    enum Source {
        case image(Int)
        case texture(Int)
    }

    let source: Source
    let size: CGFloat
    let allowsPreview: Bool

    @Environment(GLBDocument.self) private var document
    @State private var showingPreview = false

    init(image index: Int, size: CGFloat = 48, allowsPreview: Bool = true) {
        self.source = .image(index)
        self.size = size
        self.allowsPreview = allowsPreview
    }

    init(texture index: Int, size: CGFloat = 48, allowsPreview: Bool = true) {
        self.source = .texture(index)
        self.size = size
        self.allowsPreview = allowsPreview
    }

    var body: some View {
        let nsImage = resolve()
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(.background.opacity(0.5))
            if let nsImage {
                SwiftUI.Image(nsImage: nsImage)
                    .resizable()
                    .interpolation(.medium)
                    .aspectRatio(contentMode: .fit)
                    .padding(2)
            } else {
                Image(systemName: "photo")
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(width: size, height: size)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(.separator, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if allowsPreview, nsImage != nil { showingPreview = true }
        }
        .onHover { hovering in
            if allowsPreview, nsImage != nil {
                if hovering { NSCursor.pointingHand.push() } else { NSCursor.pop() }
            }
        }
        .help(allowsPreview && nsImage != nil ? "Click to preview at full size" : "")
        .popover(isPresented: $showingPreview, arrowEdge: .leading) {
            if let nsImage {
                FullSizeImagePreview(image: nsImage, label: previewLabel)
            }
        }
    }

    private var previewLabel: String {
        switch source {
        case .image(let i):   return "Image \(i)"
        case .texture(let i): return "Texture \(i)"
        }
    }

    private func resolve() -> NSImage? {
        switch source {
        case .image(let i):
            guard let img = document.file?.gltf.images?[safe: i] else { return nil }
            return ImagePreview.nsImage(for: img, in: document.file)
        case .texture(let i):
            guard let img = ImagePreview.image(forTextureIndex: i, in: document.file) else {
                return nil
            }
            return ImagePreview.nsImage(for: img, in: document.file)
        }
    }
}

/// Full-size popover content for a thumbnail click. Sized to fit common screens
/// without dominating the display.
private struct FullSizeImagePreview: View {

    let image: NSImage
    let label: String

    private let maxDim: CGFloat = 700

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(.headline)
                Spacer()
                Text("\(Int(image.size.width)) × \(Int(image.size.height))")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
            SwiftUI.Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: maxDim, maxHeight: maxDim)
                .background(.black.opacity(0.25))
                .overlay(
                    RoundedRectangle(cornerRadius: 4).stroke(.separator, lineWidth: 1)
                )
        }
        .padding(14)
        .frame(idealWidth: idealWidth(for: image.size, max: maxDim),
               idealHeight: idealHeight(for: image.size, max: maxDim))
    }

    private func idealWidth(for size: CGSize, max: CGFloat) -> CGFloat {
        min(max, size.width) + 28    // padding allowance
    }

    private func idealHeight(for size: CGSize, max: CGFloat) -> CGFloat {
        let scale = min(1, max / Swift.max(size.width, 1))
        return min(max, size.height * scale) + 60   // header + padding
    }
}
