import Foundation
import AppKit

/// Scans standard macOS application directories for installed .app bundles.
class AppDiscoveryService {
    static let shared = AppDiscoveryService()

    private let searchPaths: [String] = [
        "/Applications",
        "/Applications/Utilities",
        NSHomeDirectory() + "/Applications",
        "/System/Applications"
    ]

    private var cachedApps: [InstalledApp]?

    /// Discovers all installed applications asynchronously.
    func discoverApps(forceRefresh: Bool = false) async -> [InstalledApp] {
        if let cached = cachedApps, !forceRefresh {
            return cached
        }

        let apps = await withCheckedContinuation { (continuation: CheckedContinuation<[InstalledApp], Never>) in
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else {
                    continuation.resume(returning: [])
                    return
                }
                let result = self.scanApplications()
                continuation.resume(returning: result)
            }
        }

        cachedApps = apps
        return apps
    }

    /// Scans all search paths for .app bundles and extracts metadata.
    private func scanApplications() -> [InstalledApp] {
        var apps: [InstalledApp] = []
        var seenBundleIDs: Set<String> = []
        let fileManager = FileManager.default

        for searchPath in searchPaths {
            let dirURL = URL(fileURLWithPath: searchPath)
            guard let contents = try? fileManager.contentsOfDirectory(
                at: dirURL,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            ) else {
                continue
            }

            for itemURL in contents where itemURL.pathExtension == "app" {
                guard let app = extractAppInfo(from: itemURL) else { continue }
                if !seenBundleIDs.contains(app.bundleID) {
                    seenBundleIDs.insert(app.bundleID)
                    apps.append(app)
                }
            }
        }

        return apps.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    /// Extracts app metadata from a .app bundle.
    private func extractAppInfo(from appURL: URL) -> InstalledApp? {
        let plistURL = appURL.appendingPathComponent("Contents/Info.plist")
        guard let plistData = try? Data(contentsOf: plistURL),
              let plist = try? PropertyListSerialization.propertyList(
                from: plistData,
                options: [],
                format: nil
              ) as? [String: Any] else {
            return nil
        }

        let bundleID = plist["CFBundleIdentifier"] as? String ?? ""
        guard !bundleID.isEmpty else { return nil }

        let displayName = plist["CFBundleDisplayName"] as? String
            ?? plist["CFBundleName"] as? String
            ?? appURL.deletingPathExtension().lastPathComponent

        let icon = NSWorkspace.shared.icon(forFile: appURL.path)
        icon.size = NSSize(width: 32, height: 32)

        return InstalledApp(
            id: bundleID,
            name: displayName,
            bundleID: bundleID,
            path: appURL.path,
            icon: icon
        )
    }

    /// Clears cached results.
    func clearCache() {
        cachedApps = nil
    }
}
