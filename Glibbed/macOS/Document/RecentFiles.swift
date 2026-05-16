//
//  RecentFiles.swift
//

import Foundation
import Observation
import AppKit

@Observable @MainActor
final class RecentFiles {

    private let key = "GLBDocument.recents"
    private let limit = 10

    private(set) var urls: [URL]

    init() {
        let stored = UserDefaults.standard.array(forKey: key) as? [String] ?? []
        self.urls = stored.compactMap(URL.init(string:))
    }

    func note(_ url: URL) {
        urls.removeAll(where: { $0 == url })
        urls.insert(url, at: 0)
        if urls.count > limit { urls.removeLast(urls.count - limit) }
        UserDefaults.standard.set(urls.map(\.absoluteString), forKey: key)
        NSDocumentController.shared.noteNewRecentDocumentURL(url)
    }

    func clear() {
        urls.removeAll()
        UserDefaults.standard.removeObject(forKey: key)
        NSDocumentController.shared.clearRecentDocuments(nil)
    }
}
