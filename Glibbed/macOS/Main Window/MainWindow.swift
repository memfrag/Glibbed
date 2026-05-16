//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import SwiftUI
import SwiftUIToolbox
import Sparkle

struct MainWindow: Scene {

    let updater: SPUUpdater

    var body: some Scene {

        WindowGroup {
            RootContentView()
                .frame(minWidth: 600, minHeight: 400)
                .background(AlwaysOnTop())
                .appEnvironment(.default)
                #if os(macOS)
                .terminatesAppWhenClosed()
                #endif
        }
        .commands {
            AboutCommand()
            CheckForUpdatesCommand(updater: updater)
            SidebarCommands()
            AlwaysOnTopCommand()
            HelpCommands()
            FileCommands(document: AppEnvironment.default.glbDocument)

            // Drop the default "New Window" item.
            CommandGroup(replacing: .newItem, addition: { })
        }
    }
}
