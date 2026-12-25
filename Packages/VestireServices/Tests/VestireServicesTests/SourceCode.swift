import Foundation

/// Reads the source code of the app and its packages, so promises can't become wrong unnoticed:
/// what Profil → Datenschutz says (P-01, P-02) and how the screens reach the data (P4 of the brief).
enum SourceCode {
    static let repository = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()

    /// The app and its packages: file name → code without comment lines.
    static let files = read(["Vestire"] + ["DesignSystem", "VestireCore", "VestireServices"].map { "Packages/\($0)/Sources" })
    /// Only the screens and their view models.
    static let features = read(["Vestire/Features"])

    /// Every text in quotes, outside of comment lines.
    static var texts: [String] { files.values.flatMap { $0.matches(of: /"[^"\n]*"/).map { String($0.output) } } }

    private static func read(_ folders: [String]) -> [String: String] {
        var result: [String: String] = [:]
        for folder in folders {
            let urls = FileManager.default.enumerator(at: repository.appending(path: folder), includingPropertiesForKeys: nil)
            for case let url as URL in urls ?? .init() where url.pathExtension == "swift" {
                guard let text = try? String(contentsOf: url, encoding: .utf8) else { continue }
                result[url.lastPathComponent] = text.split(separator: "\n", omittingEmptySubsequences: false)
                    .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
                    .joined(separator: "\n")
            }
        }
        return result
    }

    static func files(using pattern: String, in files: [String: String] = files) throws -> Set<String> {
        let regex = try Regex(pattern)
        return Set(files.filter { $0.value.contains(regex) }.keys)
    }
}
