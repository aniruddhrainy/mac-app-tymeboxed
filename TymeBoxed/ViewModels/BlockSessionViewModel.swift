import Foundation
import Combine

/// ViewModel for the Block Session tab. Orchestrates app and URL blocking services.
@MainActor
class BlockSessionViewModel: ObservableObject {
    @Published var currentSession: BlockSession?
    @Published var isBlocking: Bool = false
    @Published var elapsedTimeString: String = "00:00:00"
    @Published var errorMessage: String?
    @Published var showError: Bool = false

    private let appBlockingService = AppBlockingService.shared
    private let urlBlockingService = URLBlockingService.shared
    private var timerCancellable: AnyCancellable?
    private var config = TymeBoxedConfig.load()

    var blockedAppCount: Int {
        currentSession?.blockedAppBundleIDs.count ?? 0
    }

    var blockedDomainCount: Int {
        currentSession?.blockedDomains.count ?? 0
    }

    /// Starts a blocking session with the given apps and domains.
    func startBlocking(appBundleIDs: Set<String>, domains: [String]) async {
        guard !appBundleIDs.isEmpty || !domains.isEmpty else {
            errorMessage = "Please select at least one app or URL before starting a block session."
            showError = true
            return
        }

        guard !isBlocking else {
            errorMessage = "A blocking session is already active."
            showError = true
            return
        }

        // Create session
        var session = BlockSession(
            isActive: true,
            startTime: Date(),
            blockedAppBundleIDs: Array(appBundleIDs),
            blockedDomains: domains
        )

        // Start app blocking
        if !appBundleIDs.isEmpty {
            appBlockingService.startBlocking(bundleIDs: appBundleIDs)
        }

        // Start URL blocking
        if !domains.isEmpty {
            do {
                try await urlBlockingService.blockDomains(domains)
            } catch {
                // If URL blocking fails, stop app blocking too
                appBlockingService.stopBlocking()
                errorMessage = "Failed to block URLs: \(error.localizedDescription)"
                showError = true
                return
            }
        }

        currentSession = session
        isBlocking = true

        // Start elapsed time timer
        startTimer()

        // Save to config
        config.previouslySelectedAppBundleIDs = Array(appBundleIDs)
        config.previouslyBlockedURLs = domains
        config.save()
    }

    /// Stops the current blocking session.
    func stopBlocking() async {
        guard isBlocking else { return }

        // Stop app blocking
        appBlockingService.stopBlocking()

        // Remove URL blocks
        do {
            try await urlBlockingService.unblockAllDomains()
        } catch {
            errorMessage = "Failed to remove URL blocks: \(error.localizedDescription). You may need to manually edit /etc/hosts."
            showError = true
        }

        // Finalize session
        stopTimer()
        currentSession?.isActive = false
        currentSession?.endTime = Date()

        if let session = currentSession {
            config.sessionHistory.append(session)
            config.save()
        }

        isBlocking = false
        currentSession = nil
        elapsedTimeString = "00:00:00"
    }

    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, let session = self.currentSession else { return }
                self.elapsedTimeString = session.formattedElapsedTime
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    func dismissError() {
        showError = false
        errorMessage = nil
    }
}
