import Foundation

protocol WeatherServicing {
    func fetchWeather(for city: String) async throws -> WeatherSnapshot
    func fetchWeather(for coordinates: Coordinates) async throws -> WeatherSnapshot
}

final class WeatherAPIService: WeatherServicing {
    private let session: URLSession
    private let apiKeyProvider: WeatherAPIKeyProviding
    private let decoder: JSONDecoder

    init(
        session: URLSession = .shared,
        apiKeyProvider: WeatherAPIKeyProviding = WeatherAPIKeyProvider()
    ) {
        self.session = session
        self.apiKeyProvider = apiKeyProvider
        self.decoder = JSONDecoder()
    }

    func fetchWeather(for city: String) async throws -> WeatherSnapshot {
        let apiKey = try apiKeyProvider.apiKey()
        let geocode: GeocodingResponse = try await request(
            endpoint: "https://api.openweathermap.org/geo/1.0/direct",
            queryItems: [
                URLQueryItem(name: "q", value: city),
                URLQueryItem(name: "limit", value: "1"),
                URLQueryItem(name: "appid", value: apiKey)
            ]
        )

        let coordinates = Coordinates(latitude: geocode.lat, longitude: geocode.lon)
        return try await fetchWeather(for: coordinates)
    }

    func fetchWeather(for coordinates: Coordinates) async throws -> WeatherSnapshot {
        let apiKey = try apiKeyProvider.apiKey()

        async let current: CurrentWeatherResponse = request(
            endpoint: "https://api.openweathermap.org/data/2.5/weather",
            queryItems: weatherQueryItems(for: coordinates, apiKey: apiKey)
        )

        async let forecast: ForecastResponse = request(
            endpoint: "https://api.openweathermap.org/data/2.5/forecast",
            queryItems: weatherQueryItems(for: coordinates, apiKey: apiKey)
        )

        let currentResponse = try await current
        let forecastResponse = try await forecast
        return mapSnapshot(current: currentResponse, forecast: forecastResponse)
    }

    private func weatherQueryItems(for coordinates: Coordinates, apiKey: String) -> [URLQueryItem] {
        [
            URLQueryItem(name: "lat", value: String(coordinates.latitude)),
            URLQueryItem(name: "lon", value: String(coordinates.longitude)),
            URLQueryItem(name: "units", value: "metric"),
            URLQueryItem(name: "appid", value: apiKey)
        ]
    }

    private func request<T: Decodable>(
        endpoint: String,
        queryItems: [URLQueryItem]
    ) async throws -> T {
        guard var components = URLComponents(string: endpoint) else {
            throw WeatherError.invalidURL
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw WeatherError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherError.invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            if httpResponse.statusCode == 404 {
                throw WeatherError.cityNotFound
            }
            if httpResponse.statusCode == 401 {
                throw WeatherError.invalidAPIKey
            }
            throw WeatherError.serverError(statusCode: httpResponse.statusCode)
        }

        if T.self == GeocodingResponse.self {
            let results = try decoder.decode([GeocodingResponse].self, from: data)
            guard let result = results.first else {
                throw WeatherError.cityNotFound
            }
            return result as! T
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw WeatherError.decodingFailed
        }
    }

    private func mapSnapshot(
        current: CurrentWeatherResponse,
        forecast: ForecastResponse
    ) -> WeatherSnapshot {
        let timezoneOffset = current.timezone
        let calendar = Calendar.weatherCalendar(timezoneOffset: timezoneOffset)
        let cityCondition = mapCondition(current.weather.first)
        let hourly = forecast.list
            .prefix(12)
            .map {
                HourlyForecast(
                    date: Date(timeIntervalSince1970: TimeInterval($0.dt)),
                    temperature: $0.main.temp,
                    condition: mapCondition($0.weather.first)
                )
            }

        let grouped = Dictionary(grouping: forecast.list) {
            calendar.startOfDay(for: Date(timeIntervalSince1970: TimeInterval($0.dt)))
        }

        let daily = grouped.keys
            .sorted()
            .prefix(5)
            .compactMap { day -> DailyForecast? in
                guard let entries = grouped[day], !entries.isEmpty else {
                    return nil
                }

                let minTemp = entries.map(\.main.tempMin).min() ?? entries[0].main.tempMin
                let maxTemp = entries.map(\.main.tempMax).max() ?? entries[0].main.tempMax
                let representative = entries[entries.count / 2]

                return DailyForecast(
                    date: day,
                    minimumTemperature: minTemp,
                    maximumTemperature: maxTemp,
                    condition: mapCondition(representative.weather.first)
                )
            }

        return WeatherSnapshot(
            cityName: current.name,
            coordinates: Coordinates(latitude: current.coord.lat, longitude: current.coord.lon),
            timezoneOffset: timezoneOffset,
            current: CurrentWeather(
                temperature: current.main.temp,
                feelsLike: current.main.feelsLike,
                humidity: current.main.humidity,
                windSpeed: current.wind.speed,
                condition: cityCondition
            ),
            hourly: hourly,
            daily: daily,
            fetchedAt: Date()
        )
    }

    private func mapCondition(_ descriptor: WeatherDescriptor?) -> WeatherCondition {
        WeatherCondition(
            name: descriptor?.main.capitalized ?? "Unknown",
            description: descriptor?.description.capitalized ?? "Unavailable",
            iconCode: descriptor?.icon ?? "01d",
            group: WeatherConditionGroup(apiValue: descriptor?.main ?? "")
        )
    }
}
