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
            Picker("Highlight style", selection: $settings.viewerHighlightStyle) {
                ForEach(HighlightStyle.allCases, id: \.self) { style in
                    Text(style.displayName).tag(style)
                }
            }
            ColorPicker("Overlay color",
                        selection: Binding(
                            get: { Color(hex: settings.viewerHighlightOverlayHex) },
                            set: { settings.viewerHighlightOverlayHex =
                                   $0.toHex() ?? settings.viewerHighlightOverlayHex }
                        ),
                        supportsOpacity: false)
                .disabled(!styleUsesOverlay(settings.viewerHighlightStyle))
            LabeledContent("Overlay opacity") {
                HStack(spacing: 6) {
                    Slider(value: $settings.viewerHighlightOverlayOpacity, in: 0...1)
                    Text("\(Int((settings.viewerHighlightOverlayOpacity * 100).rounded()))%")
                        .font(.caption.monospaced())
                        .frame(width: 36, alignment: .trailing)
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(!styleUsesOverlay(settings.viewerHighlightStyle))
            ColorPicker("Outline color",
                        selection: Binding(
                            get: { Color(hex: settings.viewerHighlightOutlineHex) },
                            set: { settings.viewerHighlightOutlineHex =
                                   $0.toHex() ?? settings.viewerHighlightOutlineHex }
                        ),
                        supportsOpacity: false)
                .disabled(!styleUsesOutline(settings.viewerHighlightStyle))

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

    private func styleUsesOverlay(_ s: HighlightStyle) -> Bool {
        s == .overlay || s == .both
    }
    private func styleUsesOutline(_ s: HighlightStyle) -> Bool {
        s == .outline || s == .both
    }
}
