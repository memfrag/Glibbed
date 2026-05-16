//
//  GLBFileDocumentWrapper.swift
//

import SwiftUI
import UniformTypeIdentifiers

/// Thin `FileDocument` wrapping raw GLB bytes, used only for SwiftUI's
/// `.fileExporter` Save-As flow. Parsing/encoding happens in `GLBDocument`.
struct GLBFileDocumentWrapper: FileDocument {

    static let readableContentTypes: [UTType] = [.glb]
    static let writableContentTypes: [UTType] = [.glb]

    let data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
