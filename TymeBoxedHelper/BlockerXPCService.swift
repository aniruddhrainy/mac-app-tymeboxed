import Foundation

class BlockerXPCService: NSObject, BlockerXPCProtocol {
    private let marker = "# TymeBoxed"
    
    func blockDomains(domains: [String], withReply reply: @escaping (Error?) -> Void) {
        let fileURL = URL(fileURLWithPath: "/etc/hosts")
        
        do {
            var existingContent = try String(contentsOf: fileURL, encoding: .utf8)
            
            // Build entries
            var entriesArray: [String] = []
            for domain in domains {
                entriesArray.append("0.0.0.0 \(domain) \(marker)")
                entriesArray.append(":: \(domain) \(marker)")
                if !domain.hasPrefix("www.") {
                    entriesArray.append("0.0.0.0 www.\(domain) \(marker)")
                    entriesArray.append(":: www.\(domain) \(marker)")
                }
            }
            let entries = entriesArray.joined(separator: "\n")
            
            existingContent += "\n" + entries + "\n"
            
            try existingContent.write(to: fileURL, atomically: false, encoding: .utf8)
            
            flushDNS()
            reply(nil)
        } catch {
            reply(error)
        }
    }
    
    func unblockAllDomains(withReply reply: @escaping (Error?) -> Void) {
        let fileURL = URL(fileURLWithPath: "/etc/hosts")
        
        do {
            let existingLines = try String(contentsOf: fileURL, encoding: .utf8).components(separatedBy: .newlines)
            let cleanedLines = existingLines.filter { !$0.contains(marker) }
            let newContent = cleanedLines.joined(separator: "\n")
            try newContent.write(to: fileURL, atomically: false, encoding: .utf8)
            
            flushDNS()
            reply(nil)
        } catch {
            reply(error)
        }
    }
    
    private func flushDNS() {
        let task = Process()
        task.launchPath = "/usr/bin/dscacheutil"
        task.arguments = ["-flushcache"]
        task.launch()
        task.waitUntilExit()
        
        let task2 = Process()
        task2.launchPath = "/usr/bin/killall"
        task2.arguments = ["-HUP", "mDNSResponder"]
        task2.launch()
        task2.waitUntilExit()
    }
}
