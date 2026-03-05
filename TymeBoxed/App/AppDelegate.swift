import AppKit

/// Application delegate for lifecycle management and cleanup.
class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Ensure we're running as a regular app (not background)
        NSApp.setActivationPolicy(.regular)
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Clean up: stop blocking if active
        let appBlockingService = AppBlockingService.shared

        // Stop app blocking synchronously since we're terminating
        if appBlockingService.isBlocking {
            // We need to run on main actor but we're already on main thread during termination
            appBlockingService.stopBlocking()
        }

        // Attempt to clean up hosts file entries
        // Run synchronously since we're terminating
        let urlBlockingService = URLBlockingService.shared
        let blockedDomains = urlBlockingService.currentlyBlockedDomains()
        if !blockedDomains.isEmpty {
            urlBlockingService.unblockAllDomainsSync()
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}
