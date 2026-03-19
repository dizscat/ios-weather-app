import Foundation

enum WeatherError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingFailed
    case cityNotFound
    case missingAPIKey
    case invalidAPIKey
    case serverError(statusCode: Int)
    case locationUnavailable
    case custom(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The weather service URL could not be created."
        case .invalidResponse:
            return "The weather service returned an invalid response."
        case .decodingFailed:
            return "The latest weather data could not be decoded."
        case .cityNotFound:
            return "We couldn't find that city. Try a different spelling."
        case .missingAPIKey:
            return "Add your OpenWeather API key to the app's Info settings to start fetching live weather."
        case .invalidAPIKey:
            return "The configured OpenWeather API key is invalid."
        case .serverError(let statusCode):
            return "The weather service failed with status code \(statusCode)."
        case .locationUnavailable:
            return "Current location is unavailable right now."
        case .custom(let message):
            return message
        }
    }
}
