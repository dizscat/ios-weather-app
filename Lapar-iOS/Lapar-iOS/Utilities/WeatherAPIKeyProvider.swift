import Foundation

protocol WeatherAPIKeyProviding {
    func apiKey() throws -> String
}

struct WeatherAPIKeyProvider: WeatherAPIKeyProviding {
    func apiKey() throws -> String {
        let rawValue = Bundle.main.object(forInfoDictionaryKey: "OPENWEATHER_API_KEY") as? String
        let key = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !key.isEmpty else {
            throw WeatherError.missingAPIKey
        }

        return key
    }
}
