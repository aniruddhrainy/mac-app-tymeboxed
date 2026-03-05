import Foundation

/// Expands a given domain into related URL variants and known associated domains.
class RelatedURLService {
    static let shared = RelatedURLService()

    /// Well-known services and all their associated domains.
    let knownServiceDomains: [String: [String]] = [
        "youtube.com": [
            "youtube.com", "www.youtube.com", "m.youtube.com",
            "youtu.be", "youtube-nocookie.com", "ytimg.com",
            "yt3.ggpht.com", "googlevideo.com", "youtube.googleapis.com"
        ],
        "facebook.com": [
            "facebook.com", "www.facebook.com", "m.facebook.com",
            "fb.com", "fbcdn.net", "facebook.net", "messenger.com"
        ],
        "twitter.com": [
            "twitter.com", "www.twitter.com", "mobile.twitter.com",
            "t.co", "twimg.com", "x.com", "www.x.com"
        ],
        "instagram.com": [
            "instagram.com", "www.instagram.com", "cdninstagram.com",
            "igsonar.com"
        ],
        "reddit.com": [
            "reddit.com", "www.reddit.com", "old.reddit.com",
            "new.reddit.com", "redd.it", "redditmedia.com",
            "redditstatic.com", "reddituploads.com"
        ],
        "tiktok.com": [
            "tiktok.com", "www.tiktok.com", "vm.tiktok.com",
            "musical.ly", "tiktokcdn.com"
        ],
        "netflix.com": [
            "netflix.com", "www.netflix.com", "nflxvideo.net",
            "nflximg.net", "nflxext.com"
        ],
        "twitch.tv": [
            "twitch.tv", "www.twitch.tv", "twitchapps.com",
            "twitchsvc.net", "jtvnw.net", "twitchstatic.com"
        ],
        "linkedin.com": [
            "linkedin.com", "www.linkedin.com", "lnkd.in",
            "licdn.com"
        ],
        "whatsapp.com": [
            "whatsapp.com", "www.whatsapp.com", "web.whatsapp.com",
            "whatsapp.net"
        ]
    ]

    /// Common subdomain prefixes to generate variants.
    private let knownSubdomains = ["m", "mobile", "app", "api", "cdn", "static", "img", "images"]

    /// Cleans a URL input string to extract the bare domain.
    func cleanDomain(_ input: String) -> String {
        var domain = input
            .replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
            .replacingOccurrences(of: "www.", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))

        // Remove path component if present
        if let slashIndex = domain.firstIndex(of: "/") {
            domain = String(domain[domain.startIndex..<slashIndex])
        }

        return domain.lowercased()
    }

    /// Generates all related URL variants for a given domain.
    func relatedURLs(for input: String) -> [String] {
        let clean = cleanDomain(input)
        guard !clean.isEmpty else { return [] }

        var variants = Set<String>()

        // Base domain and www variant
        variants.insert(clean)
        variants.insert("www.\(clean)")

        // Known subdomain variants
        for sub in knownSubdomains {
            variants.insert("\(sub).\(clean)")
        }

        // Check if this domain matches a known service
        for (serviceDomain, associatedDomains) in knownServiceDomains {
            if clean == serviceDomain ||
               clean == "www.\(serviceDomain)" ||
               associatedDomains.contains(clean) {
                // Add all associated domains for this service
                for domain in associatedDomains {
                    variants.insert(domain)
                }
            }
        }

        return Array(variants).sorted()
    }

    /// Parses multiline or comma-separated URL input into individual domains.
    func parseInput(_ input: String) -> [String] {
        let separators = CharacterSet.newlines.union(CharacterSet(charactersIn: ",;"))
        return input
            .components(separatedBy: separators)
            .map { cleanDomain($0) }
            .filter { !$0.isEmpty }
    }
}
