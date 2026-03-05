import Foundation
import AppKit
import SwiftUI

/// Blocks apps by terminating running instances and continuously polling to prevent relaunch.
class AppBlockingService {
    static let shared = AppBlockingService()

    private var blockedBundleIDs: Set<String> = []
    private var pollingTimer: Timer?
    private var workspaceObservers: [NSObjectProtocol] = []
    private(set) var isBlocking: Bool = false

    /// Starts blocking the specified app bundle IDs.
    /// Immediately terminates any running instances and begins polling every 5 seconds.
    @MainActor
    func startBlocking(bundleIDs: Set<String>) {
        guard !bundleIDs.isEmpty else { return }

        self.blockedBundleIDs = bundleIDs
        self.isBlocking = true

        // Terminate immediately
        terminateBlockedApps()

        // Setup NSWorkspace notifications for instant interception
        setupWorkspaceObservers()

        // Start polling timer as a fallback
        // Start polling timer as a fallback (aggressive 0.5s to prevent bypass)
        pollingTimer?.invalidate()
        pollingTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.terminateBlockedApps()
        }
    }

    /// Stops all app blocking and clears the blocked list.
    @MainActor
    func stopBlocking() {
        pollingTimer?.invalidate()
        pollingTimer = nil
        blockedBundleIDs.removeAll()
        isBlocking = false
        removeWorkspaceObservers()
    }

    /// Force-terminates any currently running apps that match the blocked bundle IDs.
    private func terminateBlockedApps() {
        let runningApps = NSWorkspace.shared.runningApplications
        for app in runningApps {
            checkAndTerminate(app: app)
        }
    }

    private func checkAndTerminate(app: NSRunningApplication) {
        if let bid = app.bundleIdentifier, blockedBundleIDs.contains(bid) {
            app.forceTerminate()
        }
    }

    private func setupWorkspaceObservers() {
        let nc = NSWorkspace.shared.notificationCenter
        
        let launchObserver = nc.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self, self.isBlocking,
                  let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
            self.checkAndTerminate(app: app)
        }
        
        // Also catch apps that might have been hidden/backgrounded and brought to front
        let activateObserver = nc.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self, self.isBlocking,
                  let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
            self.checkAndTerminate(app: app)
        }
        
        workspaceObservers = [launchObserver, activateObserver]
    }

    private func removeWorkspaceObservers() {
        let nc = NSWorkspace.shared.notificationCenter
        for observer in workspaceObservers {
            nc.removeObserver(observer)
        }
        workspaceObservers.removeAll()
    }



    /// Returns the set of currently blocked bundle IDs.
    var currentlyBlockedBundleIDs: Set<String> {
        return blockedBundleIDs
    }
}
