import Foundation

struct BlockSession: Codable, Identifiable {
    let id: UUID
    var isActive: Bool
    var startTime: Date?
    var endTime: Date?
    var blockedAppBundleIDs: [String]
    var blockedDomains: [String]

    var elapsedTime: TimeInterval {
        guard let start = startTime else { return 0 }
        let end = endTime ?? Date()
        return end.timeIntervalSince(start)
    }

    var formattedElapsedTime: String {
        let total = Int(elapsedTime)
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    init(
        id: UUID = UUID(),
        isActive: Bool = false,
        startTime: Date? = nil,
        endTime: Date? = nil,
        blockedAppBundleIDs: [String] = [],
        blockedDomains: [String] = []
    ) {
        self.id = id
        self.isActive = isActive
        self.startTime = startTime
        self.endTime = endTime
        self.blockedAppBundleIDs = blockedAppBundleIDs
        self.blockedDomains = blockedDomains
    }
}

/// Persistence model for saving session history and preferences
struct TymeBoxedConfig: Codable {
    var previouslyBlockedURLs: [String] = []
    var previouslySelectedAppBundleIDs: [String] = []
    var sessionHistory: [BlockSession] = []

    static let configDirectory: URL = {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("TymeBoxed")
    }()

    static let configFileURL: URL = {
        configDirectory.appendingPathComponent("config.json")
    }()

    static func load() -> TymeBoxedConfig {
        guard FileManager.default.fileExists(atPath: configFileURL.path) else {
            return TymeBoxedConfig()
        }
        do {
            let data = try Data(contentsOf: configFileURL)
            return try JSONDecoder().decode(TymeBoxedConfig.self, from: data)
        } catch {
            print("Failed to load config: \(error)")
            return TymeBoxedConfig()
        }
    }

    func save() {
        do {
            try FileManager.default.createDirectory(at: Self.configDirectory, withIntermediateDirectories: true)
            let data = try JSONEncoder().encode(self)
            try data.write(to: Self.configFileURL, options: .atomic)
        } catch {
            print("Failed to save config: \(error)")
        }
    }
}
