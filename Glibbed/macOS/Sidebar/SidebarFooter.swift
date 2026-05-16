//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import SwiftUI

struct SidebarFooter: View {

    @Environment(GLBDocument.self) private var document
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        HStack(spacing: 6) {
            if let name = filename {
                Image(systemName: "doc")
                    .foregroundStyle(.secondary)
                Text(name)
                    .font(.callout)
                    .lineLimit(1)
                    .truncationMode(.middle)
                if document.isDirty {
                    Text("•")
                        .foregroundStyle(.secondary)
                        .help("Unsaved changes")
                }
            } else {
                Text("No file open")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)

            Menu {
                Toggle("Anti-aliasing (MSAA)", isOn: $settings.viewerMSAAEnabled)
                Divider()
                SettingsLink {
                    Label("Settings…", systemImage: "gearshape")
                }
            } label: {
                Image(systemName: "gearshape")
                    .foregroundStyle(.secondary)
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .help("Viewer settings")
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
    }

    private var filename: String? {
        document.fileURL?.lastPathComponent
    }
}

#Preview {
    SidebarFooter()
        .previewEnvironment()
}
