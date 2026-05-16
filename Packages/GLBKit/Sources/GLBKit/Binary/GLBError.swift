//
//  GLBError.swift
//

import Foundation

public enum GLBError: Error, Sendable {
    case fileTooSmall(actual: Int, minimum: Int)
    case invalidMagic(at: Int, expected: UInt32, got: UInt32)
    case unsupportedVersion(UInt32)
    case lengthMismatch(headerLength: UInt32, actualLength: Int)
    case truncatedAt(offset: Int, expectedMoreBytes: Int)
    case unexpectedChunkType(at: Int, type: UInt32)
    case missingJSONChunk
    case jsonDecodeFailed(jsonPath: String, message: String)
    case jsonEncodeFailed(message: String)
    case invalidIndex(category: String, index: Int)
}

extension GLBError: LocalizedError {

    public var errorDescription: String? {
        switch self {
        case .fileTooSmall(let actual, let minimum):
            return "File too small (\(actual) bytes, minimum \(minimum))."
        case .invalidMagic(let at, let expected, let got):
            return String(
                format: "Invalid GLB magic at offset %d (expected 0x%08X, got 0x%08X).",
                at, expected, got
            )
        case .unsupportedVersion(let version):
            return "Unsupported GLB version \(version) (only version 2 is supported)."
        case .lengthMismatch(let headerLength, let actualLength):
            return "GLB length mismatch (header says \(headerLength), file has \(actualLength) bytes)."
        case .truncatedAt(let offset, let expectedMoreBytes):
            return "File truncated at offset \(offset); needed \(expectedMoreBytes) more bytes."
        case .unexpectedChunkType(let at, let type):
            return String(format: "Unexpected chunk type 0x%08X at offset %d.", type, at)
        case .missingJSONChunk:
            return "GLB file is missing its required JSON chunk."
        case .jsonDecodeFailed(let path, let message):
            return "JSON decode failed at \(path.isEmpty ? "(root)" : path): \(message)"
        case .jsonEncodeFailed(let message):
            return "JSON encode failed: \(message)"
        case .invalidIndex(let category, let index):
            return "Invalid \(category) index \(index)."
        }
    }
}
