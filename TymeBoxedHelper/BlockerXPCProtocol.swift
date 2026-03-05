import Foundation

@objc protocol BlockerXPCProtocol {
    func blockDomains(domains: [String], withReply reply: @escaping (Error?) -> Void)
    func unblockAllDomains(withReply reply: @escaping (Error?) -> Void)
}
