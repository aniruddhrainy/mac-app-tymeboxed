import Foundation

class ServiceDelegate: NSObject, NSXPCListenerDelegate {
    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        // Validate connection here ideally, but for ad-hoc we just accept it
        
        // Export our object
        newConnection.exportedInterface = NSXPCInterface(with: BlockerXPCProtocol.self)
        newConnection.exportedObject = BlockerXPCService()
        
        newConnection.resume()
        return true
    }
}

// Set up the listener using the MachService name defined in the launchd plist
let delegate = ServiceDelegate()
let listener = NSXPCListener(machServiceName: "com.tymeboxed.helper")
listener.delegate = delegate
listener.resume()

// Keep the daemon running
RunLoop.main.run()
