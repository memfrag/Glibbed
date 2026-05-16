//
//  Reindex.swift
//

import Foundation

/// Helpers for shifting and dropping integer indices when an item in a parallel
/// array is removed.
enum Reindex {

    /// Returns the new index after removing `removed`. Returns nil if `i == removed`.
    static func remap(_ i: Int, removing removed: Int) -> Int? {
        if i == removed { return nil }
        return i > removed ? i - 1 : i
    }

    /// Returns the new index after removing the indices in `removed` (sorted ascending).
    /// Returns nil if `i` is in `removed`.
    static func remap(_ i: Int, removing removed: [Int]) -> Int? {
        if removed.contains(i) { return nil }
        var shift = 0
        for r in removed {
            if r < i { shift += 1 } else { break }
        }
        return i - shift
    }

    /// In-place: drop `removed` from `array`, then shift remaining > removed down by 1.
    static func remap(_ array: inout [Int], removing removed: Int) {
        array.removeAll(where: { $0 == removed })
        for idx in array.indices {
            if array[idx] > removed { array[idx] -= 1 }
        }
    }

    /// In-place batched: drop indices in `removed` (sorted ascending) from `array`, then
    /// shift remaining indices down by the number of removed indices less than each.
    static func remap(_ array: inout [Int], removing removed: [Int]) {
        guard !removed.isEmpty else { return }
        let removedSet = Set(removed)
        var result: [Int] = []
        result.reserveCapacity(array.count)
        for v in array where !removedSet.contains(v) {
            var shift = 0
            for r in removed {
                if r < v { shift += 1 } else { break }
            }
            result.append(v - shift)
        }
        array = result
    }

    /// In-place on an optional integer: returns nil if the value equals `removed`.
    static func remap(_ value: inout Int?, removing removed: Int) {
        guard let v = value else { return }
        value = remap(v, removing: removed)
    }
}
