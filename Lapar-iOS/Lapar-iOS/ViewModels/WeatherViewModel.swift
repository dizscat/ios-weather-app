import CoreLocation
import Foundation
import SwiftUI

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var snapshot: WeatherSnapshot?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    let locationManager: LocationManager

    private let weatherService: WeatherServicing
    private let cache: WeatherCache
    private let fallbackCity = "Cupertino"
    private var lastQuery: WeatherQuery?
    private var hasBootstrapped = false

    init(
        weatherService: WeatherServicing,
        locationManager: LocationManager,
        cache: WeatherCache
    ) {
        self.weatherService = weatherService
        self.locationManager = locationManager
        self.cache = cache

        self.snapshot = cache.load()

        locationManager.onLocationUpdate = { [weak self] coordinates in
            Task { @MainActor [weak self] in
                await self?.fetchWeather(for: coordinates, source: .currentLocation)
            }
        }

        locationManager.onAuthorizationDenied = { [weak self] in
            Task { @MainActor [weak self] in
                await self?.handleLocationDenied()
            }
        }

        locationManager.onLocationError = { [weak self] message in
            Task { @MainActor [weak self] in
                self?.errorMessage = message
                await self?.fetchFallbackIfNeeded()
            }
        }
    }

    func bootstrap() async {
        guard !hasBootstrapped else { return }
        hasBootstrapped = true

        if let cached = snapshot {
            lastQuery = .coordinates(cached.coordinates, isCurrentLocation: false)
        }

        switch locationManager.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse, .notDetermined:
            locationManager.requestAccessIfNeeded()
        case .denied, .restricted:
            await fetchFallbackIfNeeded()
        @unknown default:
            await fetchFallbackIfNeeded()
        }
    }

    func searchWeather() async {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            errorMessage = "Enter a city name to search."
            return
        }

        await fetchWeather(for: trimmed)
    }

    func refresh() async {
        switch lastQuery {
        case .city(let city):
            await fetchWeather(for: city)
        case .coordinates(_, let isCurrentLocation) where isCurrentLocation:
            locationManager.requestLocation()
        case .coordinates(let coordinates, _):
            await fetchWeather(for: coordinates, source: .savedLocation)
        case .none:
            await bootstrap()
        }
    }

    func clearError() {
        errorMessage = nil
    }

    func requestCurrentLocation() {
        locationManager.requestAccessIfNeeded()
    }

    private func fetchWeather(for city: String) async {
        await performRequest {
            let snapshot = try await weatherService.fetchWeather(for: city)
            self.lastQuery = .city(city)
            self.searchText = snapshot.cityName
            self.handleSuccess(snapshot)
        }
    }

    private func fetchWeather(for coordinates: Coordinates, source: CoordinateSource) async {
        await performRequest {
            let snapshot = try await weatherService.fetchWeather(for: coordinates)
            self.lastQuery = .coordinates(coordinates, isCurrentLocation: source == .currentLocation)
            self.handleSuccess(snapshot)
        }
    }

    private func handleSuccess(_ snapshot: WeatherSnapshot) {
        withAnimation(.easeInOut(duration: 0.35)) {
            self.snapshot = snapshot
        }
        self.errorMessage = nil
        self.cache.save(snapshot)
    }

    private func handleLocationDenied() async {
        errorMessage = "Location access is off, so showing a fallback city instead."
        await fetchFallbackIfNeeded()
    }

    private func fetchFallbackIfNeeded() async {
        if snapshot == nil || (lastQuery?.isUserSelected ?? false) == false {
            await fetchWeather(for: fallbackCity)
        }
    }

    private func performRequest(_ operation: @escaping () async throws -> Void) async {
        isLoading = true
        defer { isLoading = false }

        do {
            try await operation()
        } catch {
            errorMessage = weatherMessage(for: error)
        }
    }

    private func weatherMessage(for error: Error) -> String {
        if let weatherError = error as? WeatherError, let description = weatherError.errorDescription {
            return description
        }
        return error.localizedDescription
    }
}

private enum WeatherQuery {
    case city(String)
    case coordinates(Coordinates, isCurrentLocation: Bool)

    var isUserSelected: Bool {
        switch self {
        case .city:
            return true
        case .coordinates:
            return false
        }
    }
}

private enum CoordinateSource {
    case currentLocation
    case savedLocation
}
