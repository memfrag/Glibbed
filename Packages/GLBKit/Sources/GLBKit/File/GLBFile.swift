//
//  GLBFile.swift
//

import Foundation

public struct GLBFile: Sendable {

    public var gltf: GLTF
    public var bin: Data?
    public var unknownChunks: [GLBContainer.UnknownChunk]

    public init(
        gltf: GLTF,
        bin: Data? = nil,
        unknownChunks: [GLBContainer.UnknownChunk] = []
    ) {
        self.gltf = gltf
        self.bin = bin
        self.unknownChunks = unknownChunks
    }
}
