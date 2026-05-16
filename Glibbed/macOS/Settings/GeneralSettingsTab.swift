//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import SwiftUI

struct GeneralSettingsTab: View {

    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Viewer") {
                Toggle("Anti-aliasing (MSAA)", isOn: $settings.viewerMSAAEnabled)
                Toggle("Wireframe", isOn: $settings.viewerWireframe)
                Toggle("Show bounding boxes", isOn: $settings.viewerBoundingBox)
                ColorPicker("Background",
                            selection: Binding(
                                get: { Color(hex: settings.viewerBackgroundHex) },
                                set: { settings.viewerBackgroundHex =
                                       $0.toHex() ?? settings.viewerBackgroundHex }
                            ),
                            supportsOpacity: false)
                Text("Double-click a mesh in the viewer to frame the camera on it.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(width: 420)
    }
}

#if DEBUG

#Preview {
    GeneralSettingsTab()
        .previewEnvironment()
}

#endif
