import Foundation
import AppKit
import ServiceManagement

/// Manages URL blocking via the Privileged Helper Tool daemon.
/// All entries are tagged with "# TymeBoxed" for clean removal.
class URLBlockingService {
    static let shared = URLBlockingService()

    private let marker = "# TymeBoxed"

    enum URLBlockingError: LocalizedError {
        case daemonInstallationFailed(Error)
        case xpcConnectionFailed
        case noDomainsProvided

        var errorDescription: String? {
            switch self {
            case .daemonInstallationFailed(let error):
                return "Failed to install blocking daemon: \(error.localizedDescription)"
            case .xpcConnectionFailed:
                return "Lost connection to the blocking daemon."
            case .noDomainsProvided:
                return "No domains provided for blocking."
            }
        }
    }

    /// Ensures the helper daemon is registered via SMAppService
    private func requireHelperDaemon() throws {
        // Only run on macOS 13.0+
        if #available(macOS 13.0, *) {
            let service = SMAppService.daemon(plistName: "com.tymeboxed.helper.plist")
            
            if service.status != .enabled {
                print("Daemon not enabled (status = \(service.status)). Attempting to register...")
                do {
                    try service.register()
                    print("Successfully registered daemon.")
                } catch {
                    print("Failed to register daemon: \(error)")
                    throw URLBlockingError.daemonInstallationFailed(error)
                }
            } else {
                print("Daemon already enabled.")
            }
        }
    }

    /// Creates and returns a new XPC connection
    private func createConnection() -> NSXPCConnection {
        let connection = NSXPCConnection(machServiceName: "com.tymeboxed.helper", options: .privileged)
        connection.remoteObjectInterface = NSXPCInterface(with: BlockerXPCProtocol.self)
        connection.resume()
        return connection
    }

    /// Adds blocking entries to /etc/hosts for the given domains via the helper tool.
    func blockDomains(_ domains: [String]) async throws {
        guard !domains.isEmpty else {
            throw URLBlockingError.noDomainsProvided
        }

        try requireHelperDaemon()

        let connection = createConnection()
        defer { connection.invalidate() }

        let remote = connection.remoteObjectProxyWithErrorHandler { error in
            print("XPC Connection Error during blockDomains: \(error)")
        } as? BlockerXPCProtocol

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            guard let remote = remote else {
                continuation.resume(throwing: URLBlockingError.xpcConnectionFailed)
                return
            }
            
            remote.blockDomains(domains: domains) { error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    /// Removes all TymeBoxed entries from /etc/hosts via the helper tool.
    func unblockAllDomains() async throws {
        try requireHelperDaemon()

        let connection = createConnection()
        defer { connection.invalidate() }

        let remote = connection.remoteObjectProxyWithErrorHandler { error in
            print("XPC Connection Error during unblockAllDomains: \(error)")
        } as? BlockerXPCProtocol

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            guard let remote = remote else {
                continuation.resume(throwing: URLBlockingError.xpcConnectionFailed)
                return
            }
            
            remote.unblockAllDomains { error in
                if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    /// Removes all TymeBoxed entries from /etc/hosts synchronously (for app termination).
    func unblockAllDomainsSync() {
        guard #available(macOS 13.0, *) else { return }
        let service = SMAppService.daemon(plistName: "com.tymeboxed.helper.plist")
        guard service.status == .enabled else { return }

        let connection = createConnection()
        defer { connection.invalidate() }

        let remote = connection.synchronousRemoteObjectProxyWithErrorHandler { error in
            print("Sync XPC Connection Error during termination: \(error)")
        } as? BlockerXPCProtocol

        // The method call blocks until the reply block is executed
        remote?.unblockAllDomains { _ in
            print("Synchronous unblock complete.")
        }
    }

    /// Checks which TymeBoxed entries currently exist in /etc/hosts.
    func currentlyBlockedDomains() -> [String] {
        guard let hostsContent = try? String(contentsOfFile: "/etc/hosts", encoding: .utf8) else {
            return []
        }

        return hostsContent
            .components(separatedBy: .newlines)
            .filter { $0.contains(marker) }
            .compactMap { line in
                let parts = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                guard parts.count >= 2 else { return nil }
                return parts[1] // The domain
            }
    }
}
