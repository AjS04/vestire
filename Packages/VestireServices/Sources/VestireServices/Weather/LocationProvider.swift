import CoreLocation
import Foundation
import MapKit
import Synchronization

/// Gives the device's approximate position.
public protocol LocationProviding: Sendable {
    func currentCoordinate() async throws(WeatherError) -> Coordinate
    /// The current permission. Reading it never asks the user.
    var authorization: LocationAuthorization { get }
}

/// CoreLocation, when-in-use. Reduced ("approximate") accuracy is enough — the coordinate is
/// coarsened to ~10 km before any request anyway.
public struct CoreLocationProvider: LocationProviding {
    private let timeout: Duration

    public init(timeout: Duration = .seconds(10)) {
        self.timeout = timeout
    }

    public var authorization: LocationAuthorization {
        switch CLLocationManager().authorizationStatus {
        case .notDetermined: .notDetermined
        case .denied, .restricted: .denied
        default: .allowed
        }
    }

    public func currentCoordinate() async throws(WeatherError) -> Coordinate {
        let deadline = PausableDeadline(timeout: timeout)
        do {
            return try await withThrowingTaskGroup(of: Coordinate.self) { group in
                group.addTask { try await Self.firstLocation(deadline: deadline) }
                group.addTask {
                    try await deadline.wait()
                    throw WeatherError.locationUnavailable
                }
                defer { group.cancelAll() }
                guard let coordinate = try await group.next() else { throw WeatherError.locationUnavailable }
                return coordinate
            }
        } catch let error as WeatherError {
            throw error
        } catch {
            throw .locationUnavailable
        }
    }

    private static func firstLocation(deadline: PausableDeadline) async throws -> Coordinate {
        #if os(iOS)
        // Asks for when-in-use authorization and keeps it alive while we wait for a fix.
        let session = CLServiceSession(authorization: .whenInUse)
        defer { session.invalidate() }
        #endif

        for try await update in CLLocationUpdate.liveUpdates() {
            if update.authorizationDenied || update.authorizationDeniedGlobally || update.authorizationRestricted {
                throw WeatherError.locationDenied
            }
            if let location = update.location {
                return Coordinate(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
            }
            // The permission prompt is open: the user's reading time must not count as a timeout.
            deadline.setPaused(update.authorizationRequestInProgress)
        }
        throw WeatherError.locationUnavailable
    }
}

/// A timeout that does not run while paused.
final class PausableDeadline: Sendable {
    private struct State {
        var elapsed: Duration = .zero
        var isPaused = false
    }

    private let timeout: Duration
    private let tick: Duration
    private let state = Mutex(State())

    init(timeout: Duration, tick: Duration = .milliseconds(250)) {
        self.timeout = timeout
        self.tick = tick
    }

    func setPaused(_ paused: Bool) {
        state.withLock { $0.isPaused = paused }
    }

    /// Returns once `timeout` of un-paused time has passed. Throws on cancellation.
    func wait() async throws {
        while true {
            try await Task.sleep(for: tick)
            let expired = state.withLock { state -> Bool in
                if !state.isPaused { state.elapsed += tick }
                return state.elapsed >= timeout
            }
            if expired { return }
        }
    }
}

/// Looks up a city name typed in Profil (Apple Maps geocoding).
public enum PlaceSearch {
    public static func places(matching query: String) async throws -> [ManualPlace] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let request = MKGeocodingRequest(addressString: trimmed) else { return [] }
        request.preferredLocale = Locale(identifier: "de_DE")
        let items = try await request.mapItems
        var seen = Set<String>()
        return items.compactMap { item in
            let name = item.addressRepresentations?.cityWithContext ?? item.name ?? trimmed
            guard seen.insert(name).inserted else { return nil }
            let coordinate = item.location.coordinate
            return ManualPlace(name: name, coordinate: Coordinate(latitude: coordinate.latitude, longitude: coordinate.longitude))
        }
    }
}
