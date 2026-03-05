import SwiftUI

@main
struct TymeBoxedApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            MainWindowView()
        }
        .windowStyle(.titleBar)
        .defaultSize(width: 900, height: 650)
    }
}
