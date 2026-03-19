import Foundation

struct WeatherSnapshot: Codable, Equatable {
    let cityName: String
    let coordinates: Coordinates
    let timezoneOffset: Int
    let current: CurrentWeather
    let hourly: [HourlyForecast]
    let daily: [DailyForecast]
    let fetchedAt: Date
}

struct Coordinates: Codable, Equatable, Hashable {
    let latitude: Double
    let longitude: Double
}

struct CurrentWeather: Codable, Equatable {
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let windSpeed: Double
    let condition: WeatherCondition
}

struct HourlyForecast: Codable, Equatable, Identifiable {
    let id: Date
    let date: Date
    let temperature: Double
    let condition: WeatherCondition

    init(date: Date, temperature: Double, condition: WeatherCondition) {
        self.id = date
        self.date = date
        self.temperature = temperature
        self.condition = condition
    }
}

struct DailyForecast: Codable, Equatable, Identifiable {
    let id: Date
    let date: Date
    let minimumTemperature: Double
    let maximumTemperature: Double
    let condition: WeatherCondition

    init(date: Date, minimumTemperature: Double, maximumTemperature: Double, condition: WeatherCondition) {
        self.id = date
        self.date = date
        self.minimumTemperature = minimumTemperature
        self.maximumTemperature = maximumTemperature
        self.condition = condition
    }
}

struct WeatherCondition: Codable, Equatable {
    let name: String
    let description: String
    let iconCode: String
    let group: WeatherConditionGroup
}

enum WeatherConditionGroup: String, Codable {
    case clear
    case clouds
    case rain
    case drizzle
    case thunderstorm
    case snow
    case mist
    case haze
    case fog
    case dust
    case smoke
    case sand
    case ash
    case squall
    case tornado
    case unknown

    var systemImageName: String {
        switch self {
        case .clear:
            return "sun.max.fill"
        case .clouds:
            return "cloud.fill"
        case .rain:
            return "cloud.rain.fill"
        case .drizzle:
            return "cloud.drizzle.fill"
        case .thunderstorm:
            return "cloud.bolt.rain.fill"
        case .snow:
            return "snowflake"
        case .mist, .haze, .fog, .dust, .smoke, .sand, .ash:
            return "cloud.fog.fill"
        case .squall:
            return "wind"
        case .tornado:
            return "tornado"
        case .unknown:
            return "cloud.sun.fill"
        }
    }
}

extension WeatherConditionGroup {
    init(apiValue: String) {
        self = WeatherConditionGroup(rawValue: apiValue.lowercased()) ?? .unknown
    }
}

struct GeocodingResponse: Decodable {
    let name: String
    let localNames: [String: String]?
    let lat: Double
    let lon: Double
    let country: String
    let state: String?

    enum CodingKeys: String, CodingKey {
        case name
        case localNames = "local_names"
        case lat
        case lon
        case country
        case state
    }
}

struct CurrentWeatherResponse: Decodable {
    let coord: CoordinateResponse
    let weather: [WeatherDescriptor]
    let main: MainWeatherResponse
    let wind: WindResponse
    let timezone: Int
    let name: String
}

struct ForecastResponse: Decodable {
    let list: [ForecastEntryResponse]
    let city: ForecastCityResponse
}

struct CoordinateResponse: Decodable {
    let lon: Double
    let lat: Double
}

struct WeatherDescriptor: Decodable {
    let main: String
    let description: String
    let icon: String
}

struct MainWeatherResponse: Decodable {
    let temp: Double
    let feelsLike: Double
    let humidity: Int

    enum CodingKeys: String, CodingKey {
        case temp
        case feelsLike = "feels_like"
        case humidity
    }
}

struct WindResponse: Decodable {
    let speed: Double
}

struct ForecastEntryResponse: Decodable {
    let dt: Int
    let main: ForecastMainResponse
    let weather: [WeatherDescriptor]
}

struct ForecastMainResponse: Decodable {
    let temp: Double
    let tempMin: Double
    let tempMax: Double

    enum CodingKeys: String, CodingKey {
        case temp
        case tempMin = "temp_min"
        case tempMax = "temp_max"
    }
}

struct ForecastCityResponse: Decodable {
    let name: String
    let timezone: Int
    let coord: CoordinateResponse
}
