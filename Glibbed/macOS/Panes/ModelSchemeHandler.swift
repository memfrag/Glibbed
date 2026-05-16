//
//  ModelSchemeHandler.swift
//

import Foundation
import WebKit

/// Serves `model://current.glb` requests from the in-memory bytes snapshot.
///
/// Called on a WebKit background queue. Reads from `GLBBytesSnapshot` without
/// hopping actors (the snapshot is internally locked).
///
/// Responds with `200` and the GLB bytes when a model is loaded, or `204` (no
/// content) when the snapshot is empty.
final class ModelSchemeHandler: NSObject, WKURLSchemeHandler {

    let snapshot: GLBBytesSnapshot

    init(snapshot: GLBBytesSnapshot) {
        self.snapshot = snapshot
    }

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url, url.host == "current.glb" else {
            task.didFailWithError(URLError(.badURL))
            return
        }
        if let data = snapshot.get(), !data.isEmpty {
            let response = HTTPURLResponse(
                url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                headerFields: [
                    "Content-Type": "model/gltf-binary",
                    "Content-Length": "\(data.count)",
                    "Cache-Control": "no-store",
                    "Access-Control-Allow-Origin": "*"
                ])!
            task.didReceive(response)
            task.didReceive(data)
            task.didFinish()
        } else {
            let response = HTTPURLResponse(
                url: url, statusCode: 204, httpVersion: "HTTP/1.1",
                headerFields: ["Cache-Control": "no-store",
                               "Access-Control-Allow-Origin": "*"])!
            task.didReceive(response)
            task.didFinish()
        }
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {
        // Nothing to cancel.
    }
}
