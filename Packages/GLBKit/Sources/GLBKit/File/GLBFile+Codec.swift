//
//  GLBFile+Codec.swift
//

import Foundation

public extension GLBFile {

    /// Parse a GLB byte buffer into a typed `GLBFile`.
    static func load(from data: Data) throws -> GLBFile {
        let parsed = try GLBContainer.parse(data)
        let decoder = JSONDecoder()
        do {
            var gltf = try decoder.decode(GLTF.self, from: parsed.json)
            gltf.stampIDs()
            return GLBFile(gltf: gltf, bin: parsed.bin, unknownChunks: parsed.unknownChunks)
        } catch let decodingError as DecodingError {
            throw GLBError.jsonDecodeFailed(
                jsonPath: jsonPath(from: decodingError),
                message: humanReadable(decodingError)
            )
        }
    }

    /// Encode this `GLBFile` as a GLB byte buffer.
    func encode() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.withoutEscapingSlashes]
        do {
            let jsonData = try encoder.encode(gltf)
            return GLBContainer.encode(json: jsonData, bin: bin, unknownChunks: unknownChunks)
        } catch let error as EncodingError {
            throw GLBError.jsonEncodeFailed(message: humanReadable(error))
        }
    }
}

// MARK: - Diagnostics helpers

private func jsonPath(from error: DecodingError) -> String {
    let path: [CodingKey]
    switch error {
    case .typeMismatch(_, let context),
         .valueNotFound(_, let context),
         .keyNotFound(_, let context),
         .dataCorrupted(let context):
        path = context.codingPath
    @unknown default:
        path = []
    }
    return path.map { key in
        if let i = key.intValue { return "[\(i)]" }
        return "." + key.stringValue
    }.joined()
}

private func humanReadable(_ error: DecodingError) -> String {
    switch error {
    case .typeMismatch(let type, let context):
        return "expected \(type), \(context.debugDescription)"
    case .valueNotFound(let type, let context):
        return "missing \(type), \(context.debugDescription)"
    case .keyNotFound(let key, let context):
        return "missing key '\(key.stringValue)', \(context.debugDescription)"
    case .dataCorrupted(let context):
        return context.debugDescription
    @unknown default:
        return String(describing: error)
    }
}

private func humanReadable(_ error: EncodingError) -> String {
    switch error {
    case .invalidValue(_, let context):
        return context.debugDescription
    @unknown default:
        return String(describing: error)
    }
}
