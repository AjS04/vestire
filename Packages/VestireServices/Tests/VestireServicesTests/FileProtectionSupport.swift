import Foundation

/// The virtual Macs of GitHub Actions and the Simulator don't store a protection level, so the tests that
/// read it back run only where a plain file can have one. `PrivacyAuditTests.fileProtection` runs everywhere.
enum FileProtectionSupport {
    static let isAvailable: Bool = {
        let file = FileManager.default.temporaryDirectory.appending(path: "protection-\(UUID().uuidString)")
        let path = file.path(percentEncoded: false)
        defer { try? FileManager.default.removeItem(at: file) }
        do {
            try Data([0x01]).write(to: file)
            try FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: path)
            return try FileManager.default.attributesOfItem(atPath: path)[.protectionKey] as? FileProtectionType == .complete
        } catch {
            return false
        }
    }()
}
