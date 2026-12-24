import Testing

/// P4 of the brief: the user interface reaches the data through a repository.
@Suite("Architecture (P4)")
struct ArchitectureTests {
    @Test("The screens are found")
    func found() {
        #expect(SourceCode.features.count > 60)
        #expect(SourceCode.features.keys.contains("HeuteView.swift"))
    }

    /// Use `WardrobeRepository` in a view model instead.
    @Test("No screen reads or changes the database directly")
    func noDatabaseInFeatures() throws {
        let pattern = "@Query|modelContext|ModelContext|modelContainer|ModelContainer|FetchDescriptor|import SwiftData"
        #expect(try SourceCode.files(using: pattern, in: SourceCode.features) == [])
    }
}
