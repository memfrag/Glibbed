//
//  SkinInspector.swift
//

import SwiftUI
import GLBKit

struct SkinInspector: View {

    let index: Int
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let skin = document.file?.gltf.skins?[safe: index] {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Skin \(index)").font(.headline)
                    RenameField(placeholder: "Name", value: skin.name) { name in
                        document.renameSkin(at: index, to: name)
                    }
                    Divider()
                    if let ibm = skin.inverseBindMatrices {
                        fieldRow("Inverse bind matrices", value: "accessor \(ibm)")
                    }
                    if let s = skin.skeleton {
                        fieldRow("Skeleton", value: "node \(s)")
                    }
                    fieldRow("Joints", value: "\(skin.joints.count)")
                    extrasSection(extras: skin.extras,
                                  extensions: skin.extensions,
                                  unknown: skin.unknownFields)
                }
                .padding(12)
            }
            .safeAreaInset(edge: .bottom) {
                Button(role: .destructive) {
                    document.removeSkin(at: index)
                } label: {
                    Label("Remove Skin", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .padding()
            }
        } else {
            ContentUnavailableView("Skin not found", systemImage: "questionmark.circle")
        }
    }
}
