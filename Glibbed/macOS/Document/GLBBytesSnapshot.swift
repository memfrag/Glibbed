//
//  GLBBytesSnapshot.swift
//

import Foundation
import os

/// Thread-safe holder for the most recently encoded GLB bytes.
///
/// The `WKURLSchemeHandler` is invoked on a background WebKit queue, while the
/// document state is `@MainActor`. We snapshot bytes into this holder whenever the
/// document mutates and the handler reads it without hopping actors.
public final class GLBBytesSnapshot: @unchecked Sendable {

    private let lock = OSAllocatedUnfairLock<Data?>(initialState: nil)

    public init() {}

    public func get() -> Data? {
        lock.withLock { $0 }
    }

    public func set(_ data: Data) {
        lock.withLock { $0 = data }
    }

    public func clear() {
        lock.withLock { $0 = nil }
    }
}
