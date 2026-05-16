//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import SwiftUI
import SwiftUIToolbox
import GLBKit

struct Sidebar: View {

    @Environment(GLBDocument.self) private var document
    @Environment(AppSettings.self) private var settings

    @State private var isInspectorPresented: Bool = true
    @State private var showingViewerSettings: Bool = false

    /// IDs of expanded rows. Maintained for the lifetime of the loaded session,
    /// reset when a new file is opened (see `.onChange` below).
    @State private var expandedIDs: Set<String> = []

    var body: some View {
        @Bindable var doc = document
        @Bindable var settings = settings
        NavigationSplitView {
            Group {
                if document.loadingURL != nil {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Loading…").foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let file = document.file {
                    let tree = TreeBuilder.build(from: file.gltf, filter: document.searchText)
                    ScrollViewReader { proxy in
                        List(selection: $doc.selection) {
                            ForEach(tree, id: \.id) { node in
                                TreeRow(node: node, expandedIDs: $expandedIDs)
                            }
                        }
                        .listStyle(.sidebar)
                        .onChange(of: document.selection) { _, newValue in
                            guard let newValue else { return }
                            expandAncestors(of: newValue)
                            // Defer the scroll until after the expansion has been
                            // applied so the row actually exists in the layout.
                            DispatchQueue.main.async {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    proxy.scrollTo(newValue, anchor: .center)
                                }
                            }
                        }
                    }
                } else {
                    EmptyStateView()
                }
            }
            .frame(minWidth: 220, idealWidth: 260, maxWidth: 360)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                SidebarFooter()
            }
            .searchable(text: $doc.searchText,
                        placement: .sidebar,
                        prompt: "Filter by name")
            .dropDestination(for: URL.self) { urls, _ in
                guard let url = urls.first(where: { $0.pathExtension.lowercased() == "glb" }) else {
                    return false
                }
                document.requestOpen(url)
                return true
            }
            .onChange(of: document.fileURL) { _, _ in
                // Reset expansion state when a new file opens.
                expandedIDs.removeAll()
            }
        } detail: {
            ModelViewerPane()
        }
        .inspector(isPresented: $isInspectorPresented) {
            InspectorPanel()
                .inspectorColumnWidth(min: 220, ideal: 280, max: 380)
        }
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button { document.requestOpen() } label: {
                    Label("Open", systemImage: "folder")
                }
            }
            ToolbarSpacer()
            ToolbarItem(placement: .secondaryAction) {
                Button { showingViewerSettings.toggle() } label: {
                    Label("Viewer settings", systemImage: "gearshape")
                }
                .help("Viewer settings")
                .popover(isPresented: $showingViewerSettings, arrowEdge: .bottom) {
                    ViewerSettingsPopover()
                }
            }
            ToolbarSpacer()
            ToolbarItem(placement: .automatic) {
                Button { isInspectorPresented.toggle() } label: {
                    Label("Toggle Inspector", systemImage: "sidebar.trailing")
                }
            }
        }
    }

    /// IDs are slash-separated path strings (e.g. `"scenes/0/nodes/3/nodes/4"`).
    /// Walk every prefix and mark it expanded — except the leaf itself (selection
    /// doesn't need to be self-expanded).
    private func expandAncestors(of id: String) {
        let parts = id.split(separator: "/").map(String.init)
        var current = ""
        for (i, part) in parts.enumerated() {
            current = current.isEmpty ? part : current + "/" + part
            if i < parts.count - 1 {
                expandedIDs.insert(current)
            }
        }
    }
}

// MARK: - Recursive row

private struct TreeRow: View {

    let node: TreeNode
    @Binding var expandedIDs: Set<String>
    @Environment(GLBDocument.self) private var document

    var body: some View {
        if let children = node.children, !children.isEmpty {
            DisclosureGroup(
                isExpanded: Binding(
                    get: { expandedIDs.contains(node.id) },
                    set: { isExpanded in
                        if isExpanded { expandedIDs.insert(node.id) }
                        else { expandedIDs.remove(node.id) }
                    }
                )
            ) {
                ForEach(children, id: \.id) { child in
                    TreeRow(node: child, expandedIDs: $expandedIDs)
                }
            } label: {
                rowLabel
            }
        } else {
            rowLabel
        }
    }

    private var rowLabel: some View {
        Label(node.title, systemImage: TreeIcons.icon(for: node.kind))
            .tag(Optional(node.id))
            .contextMenu { contextMenu(for: node.kind) }
    }

    @ViewBuilder
    private func contextMenu(for kind: TreeNode.Kind) -> some View {
        switch kind {
        case .scene(let i):
            Button("Remove Scene", systemImage: "trash", role: .destructive) {
                document.removeScene(at: i)
            }
        case .node(let i):
            Button("Remove Node", systemImage: "trash", role: .destructive) {
                document.removeNode(at: i)
            }
        case .mesh(let i):
            Button("Remove Mesh", systemImage: "trash", role: .destructive) {
                document.removeMesh(at: i)
            }
        case .material(let i):
            Button("Remove Material", systemImage: "trash", role: .destructive) {
                document.removeMaterial(at: i)
            }
        case .camera(let i):
            Button("Remove Camera", systemImage: "trash", role: .destructive) {
                document.removeCamera(at: i)
            }
        case .animation(let i):
            Button("Remove Animation", systemImage: "trash", role: .destructive) {
                document.removeAnimation(at: i)
            }
        case .skin(let i):
            Button("Remove Skin", systemImage: "trash", role: .destructive) {
                document.removeSkin(at: i)
            }
        default:
            EmptyView()
        }
    }
}

// MARK: - Empty state

private struct EmptyStateView: View {
    @Environment(GLBDocument.self) private var document
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "cube.transparent")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No model loaded").font(.headline)
            Text("Open a .glb file to view its contents.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Open .glb…") { document.requestOpen() }
                .controlSize(.large)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
