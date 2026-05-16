//
//  Copyright © 2026 Apparata AB. All rights reserved.
//

import Foundation
import AppRouting
import GLBKit

extension AppEnvironment {

    // MARK: - Mock AppEnvironment

    #if DEBUG
    /// Builds a mock environment configured for development and preview usage.
    ///
    /// Available only in `DEBUG` builds.
    ///
    /// - Returns: A new ``AppEnvironment`` instance with mocked dependencies.
    ///
    @MainActor
    internal static func mock() -> AppEnvironment {
        let doc = GLBDocument()
        doc.file = SyntheticGLB.makeMinimal()
        doc.bytesSnapshot.set((try? doc.file?.encode()) ?? Data())
        return AppEnvironment(
            appSettings: AppSettings.mock(),
            authService: AuthService.mock(),
            engineeringMode: EngineeringMode.shared,
            glbDocument: doc
        )
    }
    #endif
}
