import Foundation
import AppKit

struct InstalledApp: Identifiable, Hashable {
    let id: String          // bundle identifier
    let name: String
    let bundleID: String
    let path: String        // full path to .app
    let icon: NSImage?
    var isSelectedForBlocking: Bool = false

    // Hashable conformance ignoring icon
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: InstalledApp, rhs: InstalledApp) -> Bool {
        lhs.id == rhs.id &&
        lhs.name == rhs.name &&
        lhs.bundleID == rhs.bundleID &&
        lhs.path == rhs.path &&
        lhs.isSelectedForBlocking == rhs.isSelectedForBlocking
    }
}
