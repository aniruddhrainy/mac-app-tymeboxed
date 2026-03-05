import Foundation

/// ViewModel for the URL Selector tab.
@MainActor
class URLBlockViewModel: ObservableObject {
    @Published var urlInput: String = ""
    @Published var blockedURLs: [BlockedURL] = []
    @Published var errorMessage: String?

    private let relatedURLService = RelatedURLService.shared

    var totalSelectedDomainCount: Int {
        blockedURLs.reduce(0) { $0 + $1.selectedDomains.count }
    }

    var allSelectedDomains: [String] {
        blockedURLs.flatMap { Array($0.selectedDomains) }
    }

    /// Parses the URL input text, expands each domain, and adds to the blocked list.
    func addURLs() {
        let domains = relatedURLService.parseInput(urlInput)
        guard !domains.isEmpty else {
            errorMessage = "Please enter at least one valid URL or domain."
            return
        }

        errorMessage = nil

        for domain in domains {
            // Skip if already added
            if blockedURLs.contains(where: { $0.originalInput == domain }) {
                continue
            }

            let expanded = relatedURLService.relatedURLs(for: domain)
            let blocked = BlockedURL(
                originalInput: domain,
                expandedDomains: expanded,
                selectedDomains: Set(expanded) // All selected by default
            )
            blockedURLs.append(blocked)
        }

        urlInput = ""
    }

    /// Toggles a specific domain within a BlockedURL entry.
    func toggleDomain(_ domain: String, in blockedURL: BlockedURL) {
        guard let index = blockedURLs.firstIndex(where: { $0.id == blockedURL.id }) else { return }

        if blockedURLs[index].selectedDomains.contains(domain) {
            blockedURLs[index].selectedDomains.remove(domain)
        } else {
            blockedURLs[index].selectedDomains.insert(domain)
        }
    }

    /// Selects all domains within a BlockedURL entry.
    func selectAllDomains(in blockedURL: BlockedURL) {
        guard let index = blockedURLs.firstIndex(where: { $0.id == blockedURL.id }) else { return }
        blockedURLs[index].selectedDomains = Set(blockedURLs[index].expandedDomains)
    }

    /// Deselects all domains within a BlockedURL entry.
    func deselectAllDomains(in blockedURL: BlockedURL) {
        guard let index = blockedURLs.firstIndex(where: { $0.id == blockedURL.id }) else { return }
        blockedURLs[index].selectedDomains.removeAll()
    }

    /// Removes a BlockedURL entry entirely.
    func removeURL(_ blockedURL: BlockedURL) {
        blockedURLs.removeAll { $0.id == blockedURL.id }
    }

    /// Clears all entries.
    func clearAll() {
        blockedURLs.removeAll()
        urlInput = ""
        errorMessage = nil
    }
}
