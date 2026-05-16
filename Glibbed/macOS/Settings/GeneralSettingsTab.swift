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
                Text("Multisample anti-aliasing makes geometry edges smoother. "
                     + "Reduces performance slightly on dense scenes.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(width: 420)
    }
}

#Preview {
    GeneralSettingsTab()
        .previewEnvironment()
}
