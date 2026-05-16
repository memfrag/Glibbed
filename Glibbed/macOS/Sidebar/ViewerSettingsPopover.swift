//
//  ViewerSettingsPopover.swift
//

import SwiftUI

/// Popover content shown when the toolbar's gear button is clicked. Aggregates
/// the in-app viewer toggles and the background color picker into a single Form.
struct ViewerSettingsPopover: View {

    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Toggle("Anti-aliasing (MSAA)", isOn: $settings.viewerMSAAEnabled)
            Toggle("Wireframe", isOn: $settings.viewerWireframe)
            Toggle("Show bounding boxes", isOn: $settings.viewerBoundingBox)

            Divider()

            Toggle("Custom background", isOn: $settings.viewerBackgroundCustom)
            ColorPicker("Color",
                        selection: Binding(
                            get: { Color(hex: settings.viewerBackgroundHex) },
                            set: { settings.viewerBackgroundHex =
                                   $0.toHex() ?? settings.viewerBackgroundHex }
                        ),
                        supportsOpacity: false)
                .disabled(!settings.viewerBackgroundCustom)

            Divider()

            SettingsLink {
                Label("All Settings…", systemImage: "gearshape")
            }
        }
        .padding(16)
        .frame(width: 280)
    }
}
