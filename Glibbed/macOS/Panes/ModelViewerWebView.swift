//
//  ModelViewerWebView.swift
//

import SwiftUI
import WebKit

/// Hosts a `WKWebView` that loads the bundled Babylon Viewer.
///
/// Pushed into the page:
/// - `revision` bumps trigger a model reload.
/// - `msaa` toggles anti-aliasing.
/// - `highlightTargetsJSON` drives in-scene highlighting (JSON array of
///   `{index, name}` objects).
///
/// Pulled from the page (`onPick`):
/// - `nil` argument means the user clicked empty space (clear selection).
/// - non-nil name is the BabylonJS node name the user clicked.
struct ModelViewerWebView: NSViewRepresentable {

    let revision: Int
    let msaa: Bool
    let highlightTargetsJSON: String
    let bytesSnapshot: GLBBytesSnapshot
    let onPick: @MainActor (String?) -> Void

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let handler = ModelSchemeHandler(snapshot: bytesSnapshot)
        config.setURLSchemeHandler(handler, forURLScheme: "model")

        context.coordinator.onPick = onPick
        config.userContentController.add(context.coordinator, name: "glbpick")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isInspectable = true
        web.setValue(false, forKey: "drawsBackground")

        if let url = Bundle.main.url(forResource: "index", withExtension: "html",
                                     subdirectory: "BabylonViewer") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        context.coordinator.lastRevision = -1
        context.coordinator.lastMSAA = nil
        context.coordinator.lastHighlight = nil
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        let coord = context.coordinator
        coord.onPick = onPick

        let msaaChanged = coord.lastMSAA != msaa
        let revisionChanged = coord.lastRevision != revision

        if msaaChanged {
            coord.lastMSAA = msaa
            coord.lastRevision = revision
            let js = "typeof window.setMSAA === 'function' && window.setMSAA(\(msaa ? "true" : "false"))"
            web.evaluateJavaScript(js, completionHandler: nil)
        } else if revisionChanged {
            coord.lastRevision = revision
            let js = "typeof window.reloadModel === 'function' ? window.reloadModel() : false"
            web.evaluateJavaScript(js) { result, error in
                if error != nil || (result as? Bool) == false {
                    web.reload()
                }
            }
        }

        if coord.lastHighlight != highlightTargetsJSON {
            coord.lastHighlight = highlightTargetsJSON
            let js = "typeof window.highlightTargets === 'function' && window.highlightTargets(\(highlightTargetsJSON))"
            web.evaluateJavaScript(js, completionHandler: nil)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKScriptMessageHandler {
        var lastRevision: Int = -1
        var lastMSAA: Bool?
        var lastHighlight: String?
        var onPick: (@MainActor (String?) -> Void)?

        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard let dict = message.body as? [String: Any] else { return }
            if dict["clear"] as? Bool == true {
                Task { @MainActor in self.onPick?(nil) }
                return
            }
            if let name = dict["name"] as? String {
                Task { @MainActor in self.onPick?(name) }
            }
        }
    }
}
