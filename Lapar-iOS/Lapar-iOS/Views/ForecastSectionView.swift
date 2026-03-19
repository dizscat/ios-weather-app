import SwiftUI

struct ForecastSectionView: View {
    let title: String
    let content: AnyView

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title.uppercased())
                .font(.caption.weight(.semibold))
                .tracking(1.4)
                .foregroundStyle(.white.opacity(0.75))

            content
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial.opacity(0.45), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}

struct MetricsRowView: View {
    let snapshot: WeatherSnapshot

    var body: some View {
        HStack(spacing: 14) {
            MetricTile(title: "Feels Like", value: WeatherFormatting.temperature(snapshot.current.feelsLike), icon: "thermometer.medium")
            MetricTile(title: "Humidity", value: WeatherFormatting.humidity(snapshot.current.humidity), icon: "humidity.fill")
            MetricTile(title: "Wind", value: WeatherFormatting.windSpeed(snapshot.current.windSpeed), icon: "wind")
        }
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(.white.opacity(0.85))

            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.72))

            Text(value)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

struct HourlyForecastStripView: View {
    let items: [HourlyForecast]
    let timezoneOffset: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(items) { item in
                    VStack(spacing: 10) {
                        Text(WeatherFormatting.hourString(for: item.date, timezoneOffset: timezoneOffset))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.white.opacity(0.78))

                        Image(systemName: item.condition.group.systemImageName)
                            .font(.title3)
                            .foregroundStyle(.white)

                        Text(WeatherFormatting.temperature(item.temperature))
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 72)
                    .padding(.vertical, 14)
                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
            }
        }
    }
}

struct DailyForecastStripView: View {
    let items: [DailyForecast]
    let timezoneOffset: Int

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(WeatherFormatting.dayString(for: item.date, timezoneOffset: timezoneOffset))
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)

                        Image(systemName: item.condition.group.systemImageName)
                            .font(.title2)
                            .foregroundStyle(.white)

                        HStack(spacing: 6) {
                            Text("L \(WeatherFormatting.temperature(item.minimumTemperature))")
                                .foregroundStyle(.white.opacity(0.78))
                            Text("H \(WeatherFormatting.temperature(item.maximumTemperature))")
                                .foregroundStyle(.white)
                        }
                        .font(.subheadline.weight(.medium))
                    }
                    .frame(width: 120, alignment: .leading)
                    .padding(16)
                    .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
            }
        }
    }
}

struct ErrorBannerView: View {
    let message: String
    let dismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.yellow)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.white)

            Spacer(minLength: 8)

            Button("Dismiss", action: dismiss)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
        }
        .padding(16)
        .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

struct LoadingOverlayView: View {
    var body: some View {
        VStack(spacing: 14) {
            ProgressView()
                .tint(.white)
                .scaleEffect(1.2)

            Text("Fetching latest weather...")
                .foregroundStyle(.white.opacity(0.88))
        }
        .padding(24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}
