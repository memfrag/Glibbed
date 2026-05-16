//
//  GLBDocument.swift
//

import Foundation
import Observation
import AppKit
import GLBKit

/// The single-window app's document state. Holds the parsed GLB, the current
/// selection, dirty flag, and pending UI actions (unsaved-changes coordination).
@Observable @MainActor
final class GLBDocument {

    var fileURL: URL?
    var file: GLBFile?
    var selection: TreeNode.ID?
    var isDirty: Bool = false

    /// Surfaced via a modal alert. Set to non-nil to present.
    var lastError: PresentationError?

    /// Non-nil while a load Task is in flight (used to show a ProgressView).
    var loadingURL: URL?

    /// Sidebar search field text.
    var searchText: String = ""

    /// File menu signal: flip to true to present the Open file panel.
    var openRequested: Bool = false

    /// File menu signal: flip to true to present the Save As file panel.
    var saveAsRequested: Bool = false

    /// Pending action waiting on unsaved-changes confirmation.
    var pendingConfirmation: PendingAction?

    /// Bumped on every mutation so the WebView re-fetches the model.
    private(set) var modelRevision: Int = 0

    let recents = RecentFiles()
    let bytesSnapshot = GLBBytesSnapshot()

    private var loadTask: Task<Void, Never>?

    // MARK: - Open / Save / Close

    /// Request to open a file. If a URL is supplied, the importer is bypassed.
    func requestOpen(_ url: URL? = nil) {
        if isDirty {
            pendingConfirmation = url.map(PendingAction.openURL) ?? .openPicker
        } else if let url {
            startOpen(url)
        } else {
            openRequested = true
        }
    }

    func startOpen(_ url: URL) {
        loadTask?.cancel()
        loadingURL = url
        let task = Task<Void, Never> { [weak self] in
            do {
                let data = try Data(contentsOf: url)
                let parsed = try await Task.detached(priority: .userInitiated) {
                    try GLBFile.load(from: data)
                }.value
                try Task.checkCancellation()
                await MainActor.run {
                    guard let self else { return }
                    guard self.loadingURL == url else { return }    // superseded
                    self.file = parsed
                    self.fileURL = url
                    self.selection = nil
                    self.isDirty = false
                    self.loadingURL = nil
                    self.recents.note(url)
                    self.bytesSnapshot.set(data)
                    self.modelRevision &+= 1
                }
            } catch is CancellationError {
                return
            } catch {
                await MainActor.run {
                    guard let self, self.loadingURL == url else { return }
                    self.loadingURL = nil
                    self.lastError = PresentationError(kind: .openFailed(url: url),
                                                       message: (error as? LocalizedError)?
                                                        .errorDescription ?? "\(error)")
                }
            }
        }
        loadTask = task
    }

    func save() {
        guard let url = fileURL, let file else { return }
        do {
            let data = try file.encode()
            try data.write(to: url, options: [.atomic])
            isDirty = false
            bytesSnapshot.set(data)
        } catch {
            lastError = PresentationError(kind: .saveFailed(url: url),
                                          message: (error as? LocalizedError)?
                                            .errorDescription ?? "\(error)")
        }
    }

    func saveAs(to url: URL) {
        guard let file else { return }
        do {
            let data = try file.encode()
            try data.write(to: url, options: [.atomic])
            fileURL = url
            isDirty = false
            recents.note(url)
            bytesSnapshot.set(data)
        } catch {
            lastError = PresentationError(kind: .saveFailed(url: url),
                                          message: (error as? LocalizedError)?
                                            .errorDescription ?? "\(error)")
        }
    }

    func requestClose() {
        if isDirty { pendingConfirmation = .close } else { performClose() }
    }

    func performClose() {
        loadTask?.cancel(); loadTask = nil
        file = nil; fileURL = nil; selection = nil
        isDirty = false; loadingURL = nil
        bytesSnapshot.clear()
        modelRevision &+= 1
    }

    // MARK: - Edits

    func removeNode(at i: Int)       { mutate { try $0.removeNode(at: i) } }
    func removeScene(at i: Int)      { mutate { try $0.removeScene(at: i) } }
    func removeMesh(at i: Int)       { mutate { try $0.removeMesh(at: i) } }
    func removeMaterial(at i: Int)   { mutate { try $0.removeMaterial(at: i) } }
    func removeCamera(at i: Int)     { mutate { try $0.removeCamera(at: i) } }
    func removeAnimation(at i: Int)  { mutate { try $0.removeAnimation(at: i) } }
    func removeSkin(at i: Int)       { mutate { try $0.removeSkin(at: i) } }

    func renameScene(at i: Int, to name: String?)     { mutate { try $0.renameScene(at: i, to: name) } }
    func renameNode(at i: Int, to name: String?)      { mutate { try $0.renameNode(at: i, to: name) } }
    func renameMesh(at i: Int, to name: String?)      { mutate { try $0.renameMesh(at: i, to: name) } }
    func renameMaterial(at i: Int, to name: String?)  { mutate { try $0.renameMaterial(at: i, to: name) } }
    func renameCamera(at i: Int, to name: String?)    { mutate { try $0.renameCamera(at: i, to: name) } }
    func renameAnimation(at i: Int, to name: String?) { mutate { try $0.renameAnimation(at: i, to: name) } }
    func renameSkin(at i: Int, to name: String?)      { mutate { try $0.renameSkin(at: i, to: name) } }

    private func mutate(_ change: (inout GLBFile) throws -> Void) {
        guard var f = file else { return }
        do {
            try change(&f)
        } catch {
            lastError = PresentationError(kind: .editFailed,
                                          message: (error as? LocalizedError)?
                                            .errorDescription ?? "\(error)")
            return
        }
        file = f
        isDirty = true
        selection = nil
        do {
            bytesSnapshot.set(try f.encode())
        } catch {
            lastError = PresentationError(kind: .editFailed,
                                          message: "Failed to re-encode after edit: \(error)")
        }
        modelRevision &+= 1
    }

    // MARK: - Pending-action follow-through

    func continueAfterConfirmation(saving: Bool) {
        guard let pending = pendingConfirmation else { return }
        pendingConfirmation = nil
        if saving { save() }
        // Even if save() threw, we still execute the pending action so the user is
        // not stuck — the alert from save() will surface afterwards.
        switch pending {
        case .openURL(let url): startOpen(url)
        case .openPicker:       openRequested = true
        case .close:            performClose()
        case .quit:             NSApp.reply(toApplicationShouldTerminate: true)
        }
    }

    func cancelConfirmation() {
        if pendingConfirmation == .quit {
            NSApp.reply(toApplicationShouldTerminate: false)
        }
        pendingConfirmation = nil
    }
}

extension GLBDocument {

    enum PendingAction: Equatable {
        case openURL(URL)
        case openPicker
        case close
        case quit
    }

    struct PresentationError: Identifiable, Equatable {
        enum Kind: Equatable {
            case openFailed(url: URL)
            case saveFailed(url: URL)
            case editFailed
        }
        let id = UUID()
        let kind: Kind
        let message: String

        var title: String {
            switch kind {
            case .openFailed(let url): return "Couldn't open \(url.lastPathComponent)"
            case .saveFailed(let url): return "Couldn't save \(url.lastPathComponent)"
            case .editFailed:          return "Edit failed"
            }
        }
    }
}
