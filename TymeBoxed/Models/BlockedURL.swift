import Foundation

struct BlockedURL: Identifiable, Hashable {
    let id = UUID()
    let originalInput: String       // what user typed, e.g. "youtube.com"
    let expandedDomains: [String]   // all variants to block
    var selectedDomains: Set<String> // which ones are actually checked for blocking

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: BlockedURL, rhs: BlockedURL) -> Bool {
        lhs.id == rhs.id
    }
}
