//
//  ModelViewerWebView.swift
//

import SwiftUI
import WebKit

/// Hosts a `WKWebView` that loads the bundled Babylon Viewer.
///
/// All page-side state changes (model revision, MSAA, wireframe, bounding-box,
/// background, highlight) flow through the coordinator's `sync(_:)` method,
/// which is gated on `pageLoaded` (set by `WKNavigationDelegate.didFinish`).
/// This avoids the trap where `evaluateJavaScript` calls fire before
/// `window.setX` functions exist, silently no-op, and never get re-pushed.
struct ModelViewerWebView: NSViewRepresentable {

    let revision: Int
    let msaa: Bool
    let wireframe: Bool
    let boundingBox: Bool
    let backgroundHex: String
    let highlightStyle: String     // "none" | "outline" | "overlay" | "both"
    let highlightOverlayHex: String
    let highlightOverlayOpacity: Double
    let highlightOutlineHex: String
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
        web.navigationDelegate = context.coordinator

        if let url = Bundle.main.url(forResource: "index", withExtension: "html",
                                     subdirectory: "BabylonViewer") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        let coord = context.coordinator
        coord.onPick = onPick
        coord.wantedRevision = revision
        coord.wantedMSAA = msaa
        coord.wantedWireframe = wireframe
        coord.wantedBoundingBox = boundingBox
        coord.wantedBackground = backgroundHex
        coord.wantedHighlightStyle = highlightStyle
        coord.wantedHighlightOverlay = highlightOverlayHex
        coord.wantedHighlightOverlayOpacity = highlightOverlayOpacity
        coord.wantedHighlightOutline = highlightOutlineHex
        coord.wantedHighlight = highlightTargetsJSON
        coord.sync(web)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {

        // Page lifecycle
        var pageLoaded = false

        // Latest values requested by the SwiftUI tree
        var wantedRevision: Int = -1
        var wantedMSAA: Bool = true
        var wantedWireframe: Bool = false
        var wantedBoundingBox: Bool = false
        var wantedBackground: String = ""
        var wantedHighlightStyle: String = "both"
        var wantedHighlightOverlay: String = "#40B3FF"
        var wantedHighlightOverlayOpacity: Double = 0.30
        var wantedHighlightOutline: String = "#1A8CFF"
        var wantedHighlight: String = "[]"

        // Last values pushed to the page
        var lastRevision: Int?
        var lastMSAA: Bool?
        var lastWireframe: Bool?
        var lastBoundingBox: Bool?
        var lastBackground: String?
        var lastHighlightStyle: String?
        var lastHighlightOverlay: String?
        var lastHighlightOverlayOpacity: Double?
        var lastHighlightOutline: String?
        var lastHighlight: String?

        var onPick: (@MainActor (String?) -> Void)?

        // MARK: - Push state to page

        func sync(_ web: WKWebView) {
            guard pageLoaded else { return }

            let msaaChanged = lastMSAA != wantedMSAA
            let revisionChanged = lastRevision != wantedRevision

            if msaaChanged {
                lastMSAA = wantedMSAA
                lastRevision = wantedRevision    // setMSAA rebuilds the viewer
                let js = "typeof window.setMSAA === 'function' && window.setMSAA(\(wantedMSAA ? "true" : "false"))"
                web.evaluateJavaScript(js, completionHandler: nil)
            } else if revisionChanged {
                lastRevision = wantedRevision
                let js = "typeof window.reloadModel === 'function' ? window.reloadModel() : false"
                web.evaluateJavaScript(js) { result, error in
                    if error != nil || (result as? Bool) == false {
                        web.reload()
                    }
                }
            }

            if lastWireframe != wantedWireframe {
                lastWireframe = wantedWireframe
                let js = "typeof window.setWireframe === 'function' && window.setWireframe(\(wantedWireframe ? "true" : "false"))"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastBoundingBox != wantedBoundingBox {
                lastBoundingBox = wantedBoundingBox
                let js = "typeof window.setBoundingBox === 'function' && window.setBoundingBox(\(wantedBoundingBox ? "true" : "false"))"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastBackground != wantedBackground {
                lastBackground = wantedBackground
                let escaped = wantedBackground.replacingOccurrences(of: "\"", with: "")
                let js = "typeof window.setBackground === 'function' && window.setBackground(\"\(escaped)\")"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastHighlightStyle != wantedHighlightStyle {
                lastHighlightStyle = wantedHighlightStyle
                let js = "typeof window.setHighlightStyle === 'function' && window.setHighlightStyle(\"\(wantedHighlightStyle)\")"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastHighlightOverlay != wantedHighlightOverlay {
                lastHighlightOverlay = wantedHighlightOverlay
                let hex = wantedHighlightOverlay.replacingOccurrences(of: "\"", with: "")
                let js = "typeof window.setHighlightOverlayColor === 'function' && window.setHighlightOverlayColor(\"\(hex)\")"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastHighlightOverlayOpacity != wantedHighlightOverlayOpacity {
                lastHighlightOverlayOpacity = wantedHighlightOverlayOpacity
                let clamped = min(max(wantedHighlightOverlayOpacity, 0), 1)
                let js = "typeof window.setHighlightOverlayOpacity === 'function' && window.setHighlightOverlayOpacity(\(clamped))"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastHighlightOutline != wantedHighlightOutline {
                lastHighlightOutline = wantedHighlightOutline
                let hex = wantedHighlightOutline.replacingOccurrences(of: "\"", with: "")
                let js = "typeof window.setHighlightOutlineColor === 'function' && window.setHighlightOutlineColor(\"\(hex)\")"
                web.evaluateJavaScript(js, completionHandler: nil)
            }

            if lastHighlight != wantedHighlight {
                lastHighlight = wantedHighlight
                let js = "typeof window.highlightTargets === 'function' && window.highlightTargets(\(wantedHighlight))"
                web.evaluateJavaScript(js, completionHandler: nil)
            }
        }

        // MARK: - WKNavigationDelegate

        nonisolated func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                self.pageLoaded = true
                self.sync(webView)
            }
        }

        // MARK: - WKScriptMessageHandler

        // `message.body` is main-actor-isolated in recent SDKs, so this method
        // runs on the main actor (WebKit calls it on the main thread anyway).
        @MainActor
        func userContentController(
            _ userContentController: WKUserContentController,
            didReceive message: WKScriptMessage
        ) {
            guard let dict = message.body as? [String: Any] else { return }
            if dict["clear"] as? Bool == true {
                onPick?(nil)
                return
            }
            if let name = dict["name"] as? String {
                onPick?(name)
            }
        }
    }
}
