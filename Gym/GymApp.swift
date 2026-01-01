// GymApp.swift (legacy)
// Note: The active app entry point is App/GymApp.swift with RootContainer + FloatingTabBar.
// This file remains for reference and preview-only; it does NOT use @main.
import SwiftUI

struct LegacyRootTabApp: App {
    @StateObject private var store = GymStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
        }
    }
}
#Preview("Legacy RootTabView") {
    let store = GymStore()
    return RootTabView()
        .environmentObject(store)
}

