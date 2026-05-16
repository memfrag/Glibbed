//
//  GLBContainer.swift
//

import Foundation

/// Low-level reader and writer for the GLB 2.0 binary container.
///
/// File layout (little-endian):
///
/// - 12-byte header: magic (`glTF`), version (`2`), total length.
/// - Chunk 0: JSON. Required. Padded with `0x20` to a 4-byte boundary.
/// - Chunk 1: BIN. Optional. Padded with `0x00` to a 4-byte boundary.
/// - Additional unknown chunks. Preserved verbatim on write.
public enum GLBContainer {

    public static let magic: UInt32 = 0x46546C67       // "glTF"
    public static let version: UInt32 = 2
    public static let jsonChunkType: UInt32 = 0x4E4F534A  // "JSON"
    public static let binChunkType: UInt32 = 0x004E4942   // "BIN\0"

    public struct UnknownChunk: Sendable, Hashable {
        public let type: UInt32
        public let payload: Data

        public init(type: UInt32, payload: Data) {
            self.type = type
            self.payload = payload
        }
    }

    public struct Parsed: Sendable {
        public var json: Data
        public var bin: Data?
        public var unknownChunks: [UnknownChunk]
    }

    // MARK: - Parse

    public static func parse(_ data: Data) throws -> Parsed {
        let minimumHeader = 12
        if data.count < minimumHeader {
            throw GLBError.fileTooSmall(actual: data.count, minimum: minimumHeader)
        }

        let m = readUInt32LE(data, at: 0)
        if m != magic {
            throw GLBError.invalidMagic(at: 0, expected: magic, got: m)
        }
        let v = readUInt32LE(data, at: 4)
        if v != version {
            throw GLBError.unsupportedVersion(v)
        }
        let total = readUInt32LE(data, at: 8)
        if Int(total) != data.count {
            throw GLBError.lengthMismatch(headerLength: total, actualLength: data.count)
        }

        var offset = 12
        var json: Data?
        var bin: Data?
        var unknownChunks: [UnknownChunk] = []
        var sawJSON = false

        while offset < data.count {
            if data.count - offset < 8 {
                throw GLBError.truncatedAt(offset: offset, expectedMoreBytes: 8 - (data.count - offset))
            }
            let chunkLength = readUInt32LE(data, at: offset)
            let chunkType = readUInt32LE(data, at: offset + 4)
            let dataStart = offset + 8
            let dataEnd = dataStart + Int(chunkLength)
            if dataEnd > data.count {
                throw GLBError.truncatedAt(offset: dataStart, expectedMoreBytes: dataEnd - data.count)
            }
            let payload = data.subdata(in: dataStart ..< dataEnd)
            switch chunkType {
            case jsonChunkType:
                if sawJSON {
                    throw GLBError.unexpectedChunkType(at: offset + 4, type: chunkType)
                }
                json = unpadJSON(payload)
                sawJSON = true
            case binChunkType:
                if bin != nil {
                    throw GLBError.unexpectedChunkType(at: offset + 4, type: chunkType)
                }
                bin = unpadBIN(payload)
            default:
                unknownChunks.append(UnknownChunk(type: chunkType, payload: payload))
            }
            offset = dataEnd
        }

        guard let jsonData = json else {
            throw GLBError.missingJSONChunk
        }
        return Parsed(json: jsonData, bin: bin, unknownChunks: unknownChunks)
    }

    // MARK: - Encode

    public static func encode(
        json: Data,
        bin: Data?,
        unknownChunks: [UnknownChunk] = []
    ) -> Data {
        let paddedJSON = padJSON(json)
        let paddedBIN = bin.map(padBIN)

        var totalLength = 12 + 8 + paddedJSON.count
        if let paddedBIN { totalLength += 8 + paddedBIN.count }
        for chunk in unknownChunks {
            totalLength += 8 + padToFour(chunk.payload, pad: 0).count
        }

        var out = Data(capacity: totalLength)
        appendUInt32LE(&out, magic)
        appendUInt32LE(&out, version)
        appendUInt32LE(&out, UInt32(totalLength))

        appendUInt32LE(&out, UInt32(paddedJSON.count))
        appendUInt32LE(&out, jsonChunkType)
        out.append(paddedJSON)

        if let paddedBIN {
            appendUInt32LE(&out, UInt32(paddedBIN.count))
            appendUInt32LE(&out, binChunkType)
            out.append(paddedBIN)
        }

        for chunk in unknownChunks {
            let padded = padToFour(chunk.payload, pad: 0)
            appendUInt32LE(&out, UInt32(padded.count))
            appendUInt32LE(&out, chunk.type)
            out.append(padded)
        }

        return out
    }

    // MARK: - Padding

    private static func padJSON(_ data: Data) -> Data {
        padToFour(data, pad: 0x20)
    }

    private static func padBIN(_ data: Data) -> Data {
        padToFour(data, pad: 0x00)
    }

    private static func unpadJSON(_ data: Data) -> Data {
        // Trim trailing 0x20 spaces (the only pad byte allowed for the JSON chunk).
        var end = data.endIndex
        while end > data.startIndex {
            let prev = data.index(before: end)
            if data[prev] == 0x20 { end = prev } else { break }
        }
        return data.subdata(in: data.startIndex ..< end)
    }

    private static func unpadBIN(_ data: Data) -> Data {
        // We can't safely trim zeros from BIN — the data may legitimately end in zeros.
        // Return as-is; callers that decode through accessors only use the bytes they need.
        return data
    }

    private static func padToFour(_ data: Data, pad: UInt8) -> Data {
        let remainder = data.count % 4
        if remainder == 0 { return data }
        var padded = data
        padded.append(contentsOf: Array(repeating: pad, count: 4 - remainder))
        return padded
    }

    // MARK: - Byte helpers

    private static func readUInt32LE(_ data: Data, at offset: Int) -> UInt32 {
        let lo0 = UInt32(data[data.startIndex + offset])
        let lo1 = UInt32(data[data.startIndex + offset + 1]) << 8
        let hi0 = UInt32(data[data.startIndex + offset + 2]) << 16
        let hi1 = UInt32(data[data.startIndex + offset + 3]) << 24
        return lo0 | lo1 | hi0 | hi1
    }

    private static func appendUInt32LE(_ data: inout Data, _ value: UInt32) {
        data.append(UInt8(truncatingIfNeeded: value))
        data.append(UInt8(truncatingIfNeeded: value >> 8))
        data.append(UInt8(truncatingIfNeeded: value >> 16))
        data.append(UInt8(truncatingIfNeeded: value >> 24))
    }
}
