import Foundation
import Testing

/// Every animation must respect "Bewegung reduzieren" (P-05). `vAnimation` and `withVAnimation` do,
/// so the plain SwiftUI versions may not be used anywhere else.
struct MotionAuditTests {
    @Test func viewsAnimateOnlyThroughTheHelpers() throws {
        let root = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../../..").standardized
        let folders = ["Vestire", "Packages/DesignSystem/Sources"].map { root.appending(path: $0) }
        var checked = 0
        for folder in folders {
            let files = try #require(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil))
            for case let file as URL in files where file.pathExtension == "swift" && file.lastPathComponent != "VMotion.swift" {
                checked += 1
                let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: .newlines)
                for (index, line) in lines.enumerated() {
                    let code = line.trimmingCharacters(in: .whitespaces)
                    guard !code.hasPrefix("//") else { continue }
                    for call in ["withAnimation", ".animation(", "phaseAnimator", "keyframeAnimator", "repeatForever", ".symbolEffect("] {
                        #expect(!code.contains(call), "\(file.lastPathComponent):\(index + 1) uses \(call)")
                    }
                }
            }
        }
        #expect(checked > 50, "The audit did not find the source code.")
    }
}
