# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & run

The Xcode schemes are `Glibbed (Debug)` and `Glibbed (Release)` — **not** `Glibbed`.

```bash
# Build the app
xcodebuild -project Glibbed.xcodeproj -scheme 'Glibbed (Debug)' \
           -destination 'platform=macOS' build

# Run GLBKit's test suite (Swift Testing, not XCTest)
cd Packages/GLBKit && swift test
cd Packages/GLBKit && swift test --filter <TestName>

# Full signed / notarized / Sparkle-signed release + GitHub Release + appcast
./scripts/build-and-notarize.sh
```

Release prereqs (one-time): `xcrun notarytool store-credentials notary --apple-id <id> --team-id DR5YAK7GKS`, and an EdDSA private key in Keychain matching `SUPublicEDKey` in `Glibbed/macOS/Info.plist`. The script downloads Sparkle CLI tools into `Sparkle-tools/` on first run.

SwiftLint runs as a build phase but exits `0` if `swiftlint` isn't on `PATH` — install via Homebrew if you want lint enforcement.

## Big-picture architecture

Three layers, dependency order:

1. **`Packages/GLBKit`** — pure-Swift, no UI. Parses `.glb` (12-byte header + JSON + BIN chunks) into a typed `GLTF` model, re-emits it, and supports limited edits.

2. **App state (`Glibbed/macOS/Document/GLBDocument.swift`)** — `@Observable @MainActor` class holding the parsed `GLBFile`, current sidebar selection, dirty flag, recents, and pending-action coordination for unsaved-changes prompts. Injected via the `AppEnvironment` container (`Glibbed/macOS/App Environment/`).

3. **App UI (`Glibbed/macOS/`)** — `NavigationSplitView` with:
   - Sidebar: recursive `DisclosureGroup` tree built by `TreeBuilder` from the parsed GLTF.
   - Detail: `ModelViewerPane` hosts a `WKWebView` that loads a bundled Babylon.js viewer (`BabylonViewer/index.html` + `babylon.viewer.js`) served over a custom `model://` URL scheme handled by `ModelSchemeHandler`.
   - Inspector: `InspectorPanel` switches on the decoded selection kind and renders per-type inspectors under `Inspector/Inspectors/`.

### Round-trip fidelity is the whole point of GLBKit

Every glTF Codable struct has the same shape: typed `CodingKeys` (`CaseIterable`), plus `extensions: JSONObject?` + `extras: JSONValue?` + `unknownFields: JSONObject` captured via `UnknownFields.decode(from:knownKeys:)` (see `JSON/UnknownFields.swift`). Unknown fields are re-emitted first in `encode(to:)` so typed keys always win on collision. When adding new nested structs, follow this pattern exactly — deviations break round-trip guarantees the test suite verifies.

Two Foundation gotchas around this:

- `OrderedDictionary` from `swift-collections` encodes as an unkeyed array by default. Use the `JSONObject` wrapper (`JSON/JSONObject.swift`) which is a thin `OrderedDictionary<String, JSONValue>` with a keyed-container Codable that emits real JSON objects. Do the same for `JSONValue.object`'s payload.
- `JSONDecoder` doesn't preserve object-key source order on this platform. Order survives *within-process* re-encoding (insertion-order preserved), but not through a decode→encode round trip. Tests assert content equality, not byte equality.

### Editing → GC → BIN compaction

Every `GLBFile.remove*(at:)` in `Editing/GLBFile+Editing.swift` runs three passes:

1. **Reference cleanup** for the removed item (shift/drop indices in scenes, node children, skin joints, animation channels, etc.). `Reindex.swift` has the index-shift helper.
2. **Garbage collection** (`GarbageCollect.swift`) in strict reverse-dependency order: `cameras → meshes → skins → materials → textures → images → samplers → accessors → bufferViews → buffers`. Anything unreferenced after the removal is dropped, and remaining references reindexed.
3. **BIN compaction** (`BINCompactor.swift`) walks surviving bufferViews, unions overlapping ranges per buffer, rewrites `bufferView.byteOffset`s with 4-byte alignment between merged regions, and updates `Buffer.byteLength`. Handles shared bufferView ranges (partial overlaps become a single merged region so shared bytes appear once).

If you add a new kind of edit, make sure it lands on all three steps.

### Web ↔ native bridge (Panes/)

The Babylon viewer is `babylonjs-viewer` v1 (7.42) bundled at `BabylonViewer/babylon.viewer.js` (~5.9 MB). It exposes `BabylonViewer` globally but **not** `BABYLON` — code that needs a `Color3` clones an existing scene material's color. The viewer instance is retrieved via `BabylonViewer.viewerManager.getViewerByHTMLElement(tag)`, not `tag.viewer`.

State flow, both directions:

- Swift → JS is gated on `pageLoaded` (set by `WKNavigationDelegate.didFinish`) via a coordinator with `wantedX`/`lastX` fields (`ModelViewerWebView.Coordinator.sync(_:)`). Pushes before the page's JS functions exist would silently no-op and never re-fire; the coordinator re-syncs on didFinish and pushes only the diff on each `updateNSView`.
- JS → Swift for picks uses `WKScriptMessageHandler` on the "glbpick" name; JS posts `{name: "…"}` or `{clear: true}`.
- Model bytes are read by `ModelSchemeHandler` on a WebKit background queue. `GLBBytesSnapshot` (a lock-guarded Sendable holder) exists so the handler doesn't hop the main actor.

Highlight mapping is **name-based**, not index-based. The BabylonJS loader in this build doesn't reliably tag TransformNodes with per-node metadata, so Swift sends `[{index, name}]` pairs (falling back to `"node{i}"` for unnamed glTF nodes) and JS resolves via `scene.getTransformNodeByName` / `getMeshByName`. For picking, Swift receives a name and searches `gltf.nodes` by `.name` (with the same `"node{i}"` fallback).

### AppSettings

`AppSettings` (in `All Platforms/Infrastructure/Settings/`) is `@Observable @MainActor` and persists everything through `KeyValueStore`. Adding a new setting requires all three touch points marked by `<-- (N / 3)` comments in `AppSettings.swift`: (1) a `Key` enum case, (2) a `didSet`-observing property, (3) an initializer load with default. Also update `AppSettings+Mock.swift`'s `initialContent`.

## Non-obvious constraints

- **Deployment target is macOS 26.** `AppDesign` and `GLBKit` `Package.swift` both pin it.
- **App sandbox is off** (`ENABLE_APP_SANDBOX = NO`). No `.entitlements` file. If you re-enable sandbox for App Store distribution, add `com.apple.security.files.user-selected.read-write` and Sparkle needs a helper XPC.
- **Non-source assets** must live outside the `Glibbed/` synchronized root group — `PBXFileSystemSynchronizedRootGroup` picks up Swift files automatically but doesn't classify HTML/JS as resources. That's why `BabylonViewer/` is at project root, referenced as a folder blue-reference in the Resources build phase.
- **`Docs/BOILERPLATE.md`** documents the original template this app was built from; some names it mentions have since been deleted.
