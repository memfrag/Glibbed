//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import SwiftUI
import KeyValueStore

// MARK: - AppSettings

/// A container for application-wide user settings.
///
/// `AppSettings` provides observable properties that represent user preferences
/// and persists them using an underlying key–value store.
/// It is designed to be injected into SwiftUI views and other components
/// that depend on reactive settings.
///
@Observable @MainActor public final class AppSettings {

    // MARK: Key

    /// The keys used to store and retrieve settings from the underlying store.
    public enum Key: String {
        /// The preferred color scheme for the app.
        case colorScheme

        /// Whether the Babylon viewer uses multisample anti-aliasing.
        case viewerMSAAEnabled

        /// Whether the Babylon viewer renders materials as wireframe.
        case viewerWireframe

        /// Whether the Babylon viewer shows per-mesh bounding boxes.
        case viewerBoundingBox

        /// Hex string (#RRGGBB) for the Babylon viewer's clear color.
        case viewerBackgroundHex

        /// When false, the viewer uses its default background (skybox + IBL).
        case viewerBackgroundCustom

        /// Visual style for the selection highlight in the 3D viewer.
        case viewerHighlightStyle

        /// Hex color (#RRGGBB) used for the selection overlay fill.
        case viewerHighlightOverlayHex

        /// Hex color (#RRGGBB) used for the selection outline stroke.
        case viewerHighlightOutlineHex

        /// Opacity of the selection overlay fill (0…1).
        case viewerHighlightOverlayOpacity

        // <-- (1 / 3) Add key for new property here
    }

    // MARK: Properties

    /// The app's current color scheme preference.
    public var colorScheme: AppColorScheme {
        didSet {
            store.save(colorScheme, for: .colorScheme)
        }
    }

    /// Whether the embedded Babylon viewer enables hardware MSAA. Default `true`.
    public var viewerMSAAEnabled: Bool {
        didSet {
            store.save(viewerMSAAEnabled, for: .viewerMSAAEnabled)
        }
    }

    /// Whether the Babylon viewer renders all materials as wireframe. Default `false`.
    public var viewerWireframe: Bool {
        didSet {
            store.save(viewerWireframe, for: .viewerWireframe)
        }
    }

    /// Whether the Babylon viewer shows per-mesh bounding boxes. Default `false`.
    public var viewerBoundingBox: Bool {
        didSet {
            store.save(viewerBoundingBox, for: .viewerBoundingBox)
        }
    }

    /// Hex string (#RRGGBB) for the Babylon viewer's background clear color.
    /// Default `#1A1A1A` to match the dark canvas the viewer initialises with.
    public var viewerBackgroundHex: String {
        didSet {
            store.save(viewerBackgroundHex, for: .viewerBackgroundHex)
        }
    }

    /// When `false`, ignore `viewerBackgroundHex` and let the Babylon viewer use
    /// its default background (skybox + IBL environment). Default `false`.
    public var viewerBackgroundCustom: Bool {
        didSet {
            store.save(viewerBackgroundCustom, for: .viewerBackgroundCustom)
        }
    }

    /// Visual style for marking the selected node/mesh in the 3D viewer.
    /// Default `.both` (outline + translucent overlay).
    public var viewerHighlightStyle: HighlightStyle {
        didSet {
            store.save(viewerHighlightStyle, for: .viewerHighlightStyle)
        }
    }

    /// Hex color used for the selection overlay fill. Default `#40B3FF`.
    public var viewerHighlightOverlayHex: String {
        didSet {
            store.save(viewerHighlightOverlayHex, for: .viewerHighlightOverlayHex)
        }
    }

    /// Hex color used for the selection outline stroke. Default `#1A8CFF`.
    public var viewerHighlightOutlineHex: String {
        didSet {
            store.save(viewerHighlightOutlineHex, for: .viewerHighlightOutlineHex)
        }
    }

    /// Opacity (0…1) of the selection overlay fill. Default `0.30`.
    public var viewerHighlightOverlayOpacity: Double {
        didSet {
            store.save(viewerHighlightOverlayOpacity, for: .viewerHighlightOverlayOpacity)
        }
    }

    // <-- (2 / 3) Add property for new property here

    // MARK: Setup

    /// The key–value store that backs this settings container.
    @ObservationIgnored
    private let store: AnyKeyValueStore<AppSettings.Key>

    /// Creates a new instance of `AppSettings`.
    ///
    /// - Parameter store: The store used to persist values. If `nil`,
    ///   defaults to a `UserDefaults`-backed store.
    ///
    public init(store: AnyKeyValueStore<AppSettings.Key>? = nil) {
        self.store = store ?? .defaultStore
        colorScheme = self.store.load(.colorScheme, default: .system)
        viewerMSAAEnabled = self.store.load(.viewerMSAAEnabled, default: true)
        viewerWireframe = self.store.load(.viewerWireframe, default: false)
        viewerBoundingBox = self.store.load(.viewerBoundingBox, default: false)
        viewerBackgroundHex = self.store.load(.viewerBackgroundHex, default: "#1A1A1A")
        viewerBackgroundCustom = self.store.load(.viewerBackgroundCustom, default: false)
        viewerHighlightStyle = self.store.load(.viewerHighlightStyle, default: .both)
        viewerHighlightOverlayHex = self.store.load(.viewerHighlightOverlayHex, default: "#40B3FF")
        viewerHighlightOutlineHex = self.store.load(.viewerHighlightOutlineHex, default: "#1A8CFF")
        viewerHighlightOverlayOpacity = self.store.load(.viewerHighlightOverlayOpacity, default: 0.30)

        // <-- (3 / 3) Add initializer for new property here.
    }
}
