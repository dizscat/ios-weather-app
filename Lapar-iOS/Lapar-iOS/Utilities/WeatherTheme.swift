import SwiftUI

struct WeatherTheme {
    let topColor: Color
    let bottomColor: Color
    let accent: Color

    static func theme(for group: WeatherConditionGroup?) -> WeatherTheme {
        switch group ?? .unknown {
        case .clear:
            return WeatherTheme(topColor: Color(red: 0.97, green: 0.62, blue: 0.28), bottomColor: Color(red: 0.29, green: 0.67, blue: 0.96), accent: .yellow)
        case .clouds:
            return WeatherTheme(topColor: Color(red: 0.36, green: 0.49, blue: 0.66), bottomColor: Color(red: 0.67, green: 0.74, blue: 0.82), accent: .white)
        case .rain, .drizzle:
            return WeatherTheme(topColor: Color(red: 0.12, green: 0.23, blue: 0.39), bottomColor: Color(red: 0.34, green: 0.47, blue: 0.63), accent: Color(red: 0.67, green: 0.86, blue: 1.0))
        case .thunderstorm:
            return WeatherTheme(topColor: Color(red: 0.11, green: 0.11, blue: 0.22), bottomColor: Color(red: 0.27, green: 0.27, blue: 0.42), accent: .yellow)
        case .snow:
            return WeatherTheme(topColor: Color(red: 0.62, green: 0.76, blue: 0.89), bottomColor: Color(red: 0.87, green: 0.93, blue: 0.98), accent: .white)
        case .mist, .haze, .fog, .dust, .smoke, .sand, .ash:
            return WeatherTheme(topColor: Color(red: 0.44, green: 0.5, blue: 0.56), bottomColor: Color(red: 0.71, green: 0.75, blue: 0.8), accent: .white)
        case .squall, .tornado:
            return WeatherTheme(topColor: Color(red: 0.17, green: 0.2, blue: 0.24), bottomColor: Color(red: 0.36, green: 0.39, blue: 0.44), accent: .white)
        case .unknown:
            return WeatherTheme(topColor: Color(red: 0.18, green: 0.33, blue: 0.56), bottomColor: Color(red: 0.42, green: 0.64, blue: 0.87), accent: .white)
        }
    }
}
