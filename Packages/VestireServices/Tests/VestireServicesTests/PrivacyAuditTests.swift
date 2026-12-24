import Foundation
import Testing
@testable import VestireServices

/// Reads the source code of the app and its packages, so the promises in Profil → Datenschutz can't
/// become wrong unnoticed (P-01, P-02).
private enum SourceCode {
    static let repository = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()

    /// File name → code without comment lines.
    static let files: [String: String] = {
        var result: [String: String] = [:]
        let folders = ["Vestire"] + ["DesignSystem", "VestireCore", "VestireServices"].map { "Packages/\($0)/Sources" }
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
    }()

    static func files(using pattern: String) throws -> Set<String> {
        let regex = try Regex(pattern)
        return Set(files.filter { $0.value.contains(regex) }.keys)
    }
}

@Suite("Storage registry (P-01)")
struct StorageRegistryTests {
    @Test("The source code is found")
    func found() {
        #expect(SourceCode.files.count > 80)
    }

    @Test("Every UserDefaults key is registered for deletion in AppDefaults")
    func keys() throws {
        let declaration = try Regex(#"static let \w*[kK]ey\w*(?:: String)? = "([^"]+)""#, as: (Substring, Substring).self)
        let keys = SourceCode.files.values.flatMap { $0.matches(of: declaration).map { String($0.output.1) } }
        #expect(Set(keys) == Set(AppDefaults.allKeys))
    }

    @Test("Keys are never written as plain text where they are used, so the test above sees all of them")
    func noLiteralKeys() throws {
        #expect(try SourceCode.files(using: #"(forKey:\s*"|AppStorage\(\s*"|SceneStorage)"#) == [])
    }

    /// A new file here needs its data in `StorageLocations` or `AppDefaults` first.
    @Test("Only known files store data")
    func knownFiles() throws {
        let pattern = #"UserDefaults|@AppStorage|\.write\(|createFile\(|createDirectory\(|FileHandle|ModelConfiguration\(|SecItemAdd|NSUbiquitous|CGImageDestinationCreateWithURL|AVCaptureMovieFileOutput"#
        #expect(try SourceCode.files(using: pattern) == [
            // Stores, deleted by DataEraser.
            "ColorProfileStore.swift", "TodayStore.swift", "WeatherSettings.swift", "CalendarSettings.swift", "ImageStore.swift", "CategoryLearningStore.swift",
            "StorageLocations.swift", "DataEraser.swift", "RootView.swift", "AppSession.swift", "ProfilView.swift",
            "AppAppearance.swift", "ErscheinungsbildView.swift",
            // DEBUG only: previews and UI tests with their own data.
            "ColorProfileModel.swift", "TodayModel.swift", "WeatherModel.swift", "CalendarModel.swift", "PreviewData.swift",
            "UITestEnvironment.swift",
            // Previews and tests only; its database is in memory.
            "InMemoryWardrobeRepository.swift",
        ])
    }
}

@Suite("Privacy audit (P-02)")
struct PrivacyAuditTests {
    /// The city search under Profil → Wetter. Datenschutz names it.
    @Test("Apple gets the search text of the city search, and nothing else uses Apple's map services")
    func citySearch() throws {
        #expect(try SourceCode.files(using: #"import MapKit|MKGeocoding|MKLocalSearch|MKReverseGeocoding|CLGeocoder|import WeatherKit|import CloudKit"#) == ["LocationProvider.swift"])
        let copy = try #require(SourceCode.files["PrivacyCopy.swift"])
        #expect(copy.contains("geht dein Suchbegriff an Apple"))
    }

    /// Datenschutz and Flow-24: "Vestire liest nur Uhrzeit und Anlass, ändert nichts und lädt nichts hoch."
    @Test("Only CalendarService uses EventKit, and it never writes")
    func calendarReadOnly() throws {
        #expect(try SourceCode.files(using: #"import EventKit|EKEventStore|EKEvent\b"#) == ["CalendarService.swift"])
        let service = try #require(SourceCode.files["CalendarService.swift"])
        for write in [#"\.save\("#, #"\.remove\("#, #"\.commit\("#, "requestWriteOnlyAccess", "saveCalendar", "removeCalendar"] {
            #expect(service.contains(try Regex(write)) == false, "CalendarService must not write: \(write)")
        }
        // Only start, end, title, all-day and the calendar of an event; no notes, place, attendees or URL.
        for field in ["notes", "location", "structuredLocation", "attendees", "organizer", "url", "hasNotes"] {
            #expect(service.contains(try Regex(#"event\.\#(field)\b"#)) == false, "CalendarService must not read event.\(field)")
        }
    }

    /// The levels themselves are read back in `ImageStoreTests` and `DataEraserTests`.
    @Test("Every photo is written with file protection, and the database gets it when it is opened (V2)")
    func fileProtection() throws {
        let images = try #require(SourceCode.files["ImageStore.swift"])
        let writes = images.matches(of: try Regex(#"\.write\(.*"#)).map { String(images[$0.range]) }
        #expect(!writes.isEmpty)
        #expect(writes.allSatisfy { $0.contains(".completeFileProtection]") })
        let session = try #require(SourceCode.files["AppSession.swift"])
        #expect(session.contains("locations.protectStore()"))
    }

    @Test("Nothing is logged at all, so no item names, event titles, places or colour profile (V2)")
    func nothingIsLogged() throws {
        #expect(try SourceCode.files(using: #"\bprint\(|\bdebugPrint\(|\bdump\(|NSLog\(|os_log\(|\bLogger\(|OSSignpost|import os\b|import OSLog"#) == [])
    }

    @Test("Only Bright Sky is called over the network")
    func network() throws {
        #expect(try SourceCode.files(using: #"URLSession|URLRequest|NWConnection|import Network|WebKit|AsyncImage|contentsOf: URL\(string"#) == ["BrightSkyClient.swift"])
        #expect(try SourceCode.files(using: #"https?://"#) == ["BrightSkyClient.swift"])
        #expect(BrightSkyClient.baseURL.host() == "api.brightsky.dev")
        #expect(BrightSkyClient.baseURL.scheme == "https")
        // App Transport Security stays on: iOS refuses plain HTTP.
        let project = try String(contentsOf: SourceCode.repository.appending(path: "project.yml"), encoding: .utf8)
        #expect(!project.contains("NSAppTransportSecurity") && !project.contains("NSAllows"))
    }

    @Test("The weather request contains the rounded position and the time, nothing else")
    func weatherRequest() throws {
        let client = BrightSkyClient()
        let place = Coordinate(latitude: 51.15278, longitude: 14.98722)
        for url in [client.requestURL(for: place), client.forecastURL(for: place, from: .now, to: .now)] {
            let items = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
            let values = Dictionary(uniqueKeysWithValues: items.map { ($0.name, $0.value) })
            #expect(Set(values.keys).isSubset(of: ["lat", "lon", "date", "last_date"]))
            #expect(values["lat"] == "51.2")
            #expect(values["lon"] == "15.0")
        }
    }

    /// Apple's list of APIs that need a reason: UserDefaults, file timestamps, boot time, disk space, keyboards.
    @Test("The privacy manifest names exactly the APIs the code uses, and no tracking (V2)")
    func privacyManifest() throws {
        let data = try Data(contentsOf: SourceCode.repository.appending(path: "Vestire/Resources/PrivacyInfo.xcprivacy"))
        let manifest = try #require(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        #expect(manifest["NSPrivacyTracking"] as? Bool == false)
        #expect((manifest["NSPrivacyTrackingDomains"] as? [String])?.isEmpty == true)
        let apis = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        #expect(apis.map { $0["NSPrivacyAccessedAPIType"] as? String } == ["NSPrivacyAccessedAPICategoryUserDefaults"])
        #expect(apis.first?["NSPrivacyAccessedAPITypeReasons"] as? [String] == ["CA92.1"])
        let others = #"creationDate|modificationDate|contentModificationDateKey|creationDateKey|getattrlist|\bf?stat\(|systemUptime|mach_absolute_time|volumeAvailableCapacity|systemFreeSize|systemSize|activeInputModes"#
        #expect(try SourceCode.files(using: others) == [])
        // Only the rounded place for the weather leaves the app.
        let collected = try #require(manifest["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        #expect(collected.map { $0["NSPrivacyCollectedDataType"] as? String } == ["NSPrivacyCollectedDataTypeCoarseLocation"])
        #expect(collected.first?["NSPrivacyCollectedDataTypeTracking"] as? Bool == false)
    }

    @Test("No third-party packages (R10)")
    func packages() throws {
        for path in ["project.yml", "Packages/DesignSystem/Package.swift", "Packages/VestireCore/Package.swift", "Packages/VestireServices/Package.swift"] {
            let text = try String(contentsOf: SourceCode.repository.appending(path: path), encoding: .utf8)
            #expect(!text.contains("url:"), "\(path)")
        }
    }

    @Test("The selfie code never writes a file")
    func selfie() throws {
        let selfie = SourceCode.files.filter { $0.key.contains("Selfie") || $0.key.contains("ColorAnalysis") }
        #expect(selfie.count >= 4)
        for (name, code) in selfie {
            #expect(!code.contains(try Regex(#"\.write\(|FileManager|ImageStore|URL\(file"#)), "\(name)")
        }
    }
}
