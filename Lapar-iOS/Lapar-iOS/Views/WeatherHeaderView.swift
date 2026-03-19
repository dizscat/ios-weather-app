import SwiftUI

struct WeatherHeaderView: View {
    let snapshot: WeatherSnapshot
    let theme: WeatherTheme

    var body: some View {
        VStack(spacing: 10) {
            Text(snapshot.cityName)
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Image(systemName: snapshot.current.condition.group.systemImageName)
                .font(.system(size: 56))
                .foregroundStyle(theme.accent)
                .symbolRenderingMode(.hierarchical)

            Text(WeatherFormatting.temperature(snapshot.current.temperature))
                .font(.system(size: 78, weight: .thin, design: .rounded))
                .foregroundStyle(.white)

            Text(snapshot.current.condition.description)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white.opacity(0.92))

            Text("Updated at \(WeatherFormatting.updatedString(for: snapshot.fetchedAt, timezoneOffset: snapshot.timezoneOffset))")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 24)
    }
}
