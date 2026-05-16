//
//  BINCompactor.swift
//

import Foundation

/// Rewrites the BIN chunk after GC has removed orphan bufferViews.
///
/// Algorithm per buffer:
///
/// 1. Collect every surviving bufferView pointing at this buffer; record (oldOffset, length).
/// 2. Union all byte ranges per buffer and merge overlapping/contiguous regions.
/// 3. Emit the merged regions contiguously into the new BIN, padding to a 4-byte
///    boundary between regions (zero-filled).
/// 4. Each bufferView's new offset = newRegionStart + (oldOffset - oldRegionStart).
/// 5. Update `Buffer.byteLength` to the new BIN size for the embedded buffer.
enum BINCompactor {

    static func run(on file: inout GLBFile) {
        guard let bin = file.bin, !bin.isEmpty else {
            // No BIN to compact. Still drop the BIN if no embedded buffer remains.
            if !hasEmbeddedBuffer(file.gltf) { file.bin = nil }
            return
        }
        guard let bufferViews = file.gltf.bufferViews, !bufferViews.isEmpty else {
            // No bufferViews at all — drop the BIN.
            file.bin = nil
            if file.gltf.buffers?.isEmpty == false {
                // Update embedded buffer length to 0 (or drop it entirely).
                file.gltf.buffers?.removeAll(where: { $0.uri == nil })
                if file.gltf.buffers?.isEmpty == true { file.gltf.buffers = nil }
            }
            return
        }

        // The GLB BIN chunk feeds buffer index 0 if (and only if) that buffer has no uri.
        let embeddedBufferIndex = embeddedBufferIndex(file.gltf)
        guard let embeddedBufferIndex else {
            // Nothing to compact.
            file.bin = nil
            return
        }

        // Surviving bufferViews referencing the embedded buffer.
        struct ViewRange { let viewIndex: Int; let oldOffset: Int; let length: Int }
        var ranges: [ViewRange] = []
        for (i, bv) in bufferViews.enumerated() where bv.buffer == embeddedBufferIndex {
            ranges.append(ViewRange(viewIndex: i, oldOffset: bv.effectiveByteOffset, length: bv.byteLength))
        }

        guard !ranges.isEmpty else {
            file.bin = nil
            // Drop the (now-unused) embedded buffer.
            file.gltf.buffers?.remove(at: embeddedBufferIndex)
            if file.gltf.buffers?.isEmpty == true { file.gltf.buffers = nil }
            // Shift bufferView.buffer indices that were > embeddedBufferIndex.
            if var views = file.gltf.bufferViews {
                for j in views.indices {
                    if views[j].buffer > embeddedBufferIndex { views[j].buffer -= 1 }
                }
                file.gltf.bufferViews = views
            }
            return
        }

        // Sort by old offset; merge overlapping/contiguous into regions.
        ranges.sort { $0.oldOffset < $1.oldOffset }
        struct Region { var oldStart: Int; var oldEnd: Int; var newStart: Int }
        var regions: [Region] = []
        for r in ranges {
            let end = r.oldOffset + r.length
            if var last = regions.last, last.oldEnd >= r.oldOffset {
                last.oldEnd = max(last.oldEnd, end)
                regions[regions.count - 1] = last
            } else {
                regions.append(Region(oldStart: r.oldOffset, oldEnd: end, newStart: 0))
            }
        }

        // Assign newStart per region, packed with 4-byte alignment between regions.
        var newBIN = Data()
        for i in regions.indices {
            // Pad to 4-byte boundary.
            let pad = (4 - newBIN.count % 4) % 4
            if pad > 0 { newBIN.append(contentsOf: Array(repeating: UInt8(0), count: pad)) }
            regions[i].newStart = newBIN.count
            let slice = bin.subdata(in: regions[i].oldStart ..< regions[i].oldEnd)
            newBIN.append(slice)
        }

        // Rewrite each surviving bufferView's offset.
        if var views = file.gltf.bufferViews {
            for r in ranges {
                let region = regions.first(where: { $0.oldStart <= r.oldOffset && r.oldOffset < $0.oldEnd })!
                views[r.viewIndex].byteOffset = region.newStart + (r.oldOffset - region.oldStart)
            }
            file.gltf.bufferViews = views
        }

        file.bin = newBIN

        // Update embedded buffer byteLength.
        if var buffers = file.gltf.buffers {
            buffers[embeddedBufferIndex].byteLength = newBIN.count
            file.gltf.buffers = buffers
        }
    }

    // The embedded buffer is the one with no URI; in GLB it's typically buffer 0.
    private static func embeddedBufferIndex(_ gltf: GLTF) -> Int? {
        guard let buffers = gltf.buffers else { return nil }
        for (i, b) in buffers.enumerated() where b.uri == nil {
            return i
        }
        return nil
    }

    private static func hasEmbeddedBuffer(_ gltf: GLTF) -> Bool {
        embeddedBufferIndex(gltf) != nil
    }
}
