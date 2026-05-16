//
//  CameraInspector.swift
//

import SwiftUI
import GLBKit

struct CameraInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let camera = document.file?.gltf.cameras?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Camera \(index)").font(.headline)
                    RenameField(placeholder: "Name", value: camera.name) { name in
                        document.renameCamera(at: index, to: name)
                    }
                    Divider()
                    fieldRow("Type", value: camera.type)
                    if let p = camera.perspective {
                        Text("Perspective").font(.subheadline).foregroundStyle(.secondary)
                        if let ar = p.aspectRatio { fieldRow("Aspect ratio", value: String(format: "%.3f", ar)) }
                        fieldRow("yfov", value: String(format: "%.3f", p.yfov))
                        fieldRow("znear", value: String(format: "%.3f", p.znear))
                        if let zf = p.zfar { fieldRow("zfar", value: String(format: "%.3f", zf)) }
                    }
                    if let o = camera.orthographic {
                        Text("Orthographic").font(.subheadline).foregroundStyle(.secondary)
                        fieldRow("xmag", value: String(format: "%.3f", o.xmag))
                        fieldRow("ymag", value: String(format: "%.3f", o.ymag))
                        fieldRow("znear", value: String(format: "%.3f", o.znear))
                        fieldRow("zfar", value: String(format: "%.3f", o.zfar))
                    }
                    extrasSection(extras: camera.extras,
                                  extensions: camera.extensions,
                                  unknown: camera.unknownFields)
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeCamera(at: index)
                } label: {
                    Label("Remove Camera", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Camera not found", systemImage: "questionmark.circle")
        }
    }
}
