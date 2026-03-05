import Foundation

let connection = NSXPCConnection(machServiceName: "com.tymeboxed.helper", options: .privileged)

@objc protocol BlockerXPCProtocol {
    func blockDomains(domains: [String], withReply reply: @escaping (Error?) -> Void)
    func unblockAllDomains(withReply reply: @escaping (Error?) -> Void)
}

connection.remoteObjectInterface = NSXPCInterface(with: BlockerXPCProtocol.self)
connection.resume()

let remote = connection.synchronousRemoteObjectProxyWithErrorHandler { error in
    print("Proxy Error: \(error)")
} as? BlockerXPCProtocol

remote?.unblockAllDomains { error in
    if let error = error {
        print("Unblock Error: \(error)")
    } else {
        print("Unblock Success!")
    }
}
exit(0)
