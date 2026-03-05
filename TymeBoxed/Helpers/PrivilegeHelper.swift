import Foundation
import AppKit

/// Helper for executing privileged shell commands via NSAppleScript.
class PrivilegeHelper {
    static let shared = PrivilegeHelper()

    enum PrivilegeError: LocalizedError {
        case executionFailed(String)
        case userCancelled

        var errorDescription: String? {
            switch self {
            case .executionFailed(let detail):
                return "Privileged command failed: \(detail)"
            case .userCancelled:
                return "Administrator access was cancelled by the user."
            }
        }
    }

    /// Runs a shell command with administrator privileges.
    /// Shows a system password prompt to the user.
    func runWithPrivileges(_ shellCommand: String) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let escapedCommand = shellCommand
                    .replacingOccurrences(of: "\\", with: "\\\\")
                    .replacingOccurrences(of: "\"", with: "\\\"")

                let scriptSource = "do shell script \"\(escapedCommand)\" with administrator privileges"

                var error: NSDictionary?
                let script = NSAppleScript(source: scriptSource)
                let result = script?.executeAndReturnError(&error)

                if let error = error {
                    let message = error[NSAppleScript.errorMessage] as? String ?? "Unknown error"
                    if message.lowercased().contains("user cancel") {
                        continuation.resume(throwing: PrivilegeError.userCancelled)
                    } else {
                        continuation.resume(throwing: PrivilegeError.executionFailed(message))
                    }
                } else {
                    let output = result?.stringValue ?? ""
                    continuation.resume(returning: output)
                }
            }
        }
    }

    /// Runs a shell command without elevated privileges.
    func runCommand(_ command: String) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let process = Process()
                let pipe = Pipe()

                process.executableURL = URL(fileURLWithPath: "/bin/zsh")
                process.arguments = ["-c", command]
                process.standardOutput = pipe
                process.standardError = pipe

                do {
                    try process.run()
                    process.waitUntilExit()

                    let data = pipe.fileHandleForReading.readDataToEndOfFile()
                    let output = String(data: data, encoding: .utf8) ?? ""

                    if process.terminationStatus == 0 {
                        continuation.resume(returning: output)
                    } else {
                        continuation.resume(throwing: PrivilegeError.executionFailed(output))
                    }
                } catch {
                    continuation.resume(throwing: PrivilegeError.executionFailed(error.localizedDescription))
                }
            }
        }
    }
}
