//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import SwiftUI

struct SidebarFooter: View {

    @Environment(GLBDocument.self) private var document

    var body: some View {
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

#if DEBUG

#Preview {
    SidebarFooter()
        .previewEnvironment()
}

#endif
