import SwiftUI

struct WeatherDashboardView: View {
    @ObservedObject var viewModel: WeatherViewModel

    private var theme: WeatherTheme {
        WeatherTheme.theme(for: viewModel.snapshot?.current.condition.group)
    }

    var body: some View {
        ZStack {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    SearchBarView(
                        text: $viewModel.searchText,
                        onSubmit: {
                            Task { await viewModel.searchWeather() }
                        },
                        onLocationTap: {
                            viewModel.requestCurrentLocation()
                        }
                    )

                    if let snapshot = viewModel.snapshot {
                        WeatherHeaderView(snapshot: snapshot, theme: theme)

                        MetricsRowView(snapshot: snapshot)

                        ForecastSectionView(
                            title: "Hourly Forecast",
                            content: AnyView(
                                HourlyForecastStripView(
                                    items: snapshot.hourly,
                                    timezoneOffset: snapshot.timezoneOffset
                                )
                            )
                        )

                        ForecastSectionView(
                            title: "5-Day Forecast",
                            content: AnyView(
                                DailyForecastStripView(
                                    items: snapshot.daily,
                                    timezoneOffset: snapshot.timezoneOffset
                                )
                            )
                        )
                    } else if !viewModel.isLoading {
                        emptyState
                    }

                    if let errorMessage = viewModel.errorMessage {
                        ErrorBannerView(message: errorMessage) {
                            viewModel.clearError()
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 40)
            }
            .refreshable {
                await viewModel.refresh()
            }

            if viewModel.isLoading && viewModel.snapshot == nil {
                LoadingOverlayView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.snapshot?.current.condition.group)
        .task {
            await viewModel.bootstrap()
        }
    }

    private var background: some View {
        LinearGradient(
            colors: [theme.topColor, theme.bottomColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            ZStack {
                Circle()
                    .fill(theme.accent.opacity(0.16))
                    .frame(width: 220, height: 220)
                    .blur(radius: 6)
                    .offset(x: 120, y: -180)

                RoundedRectangle(cornerRadius: 100, style: .continuous)
                    .fill(.white.opacity(0.08))
                    .frame(width: 280, height: 280)
                    .rotationEffect(.degrees(18))
                    .offset(x: -160, y: 280)
            }
        )
        .ignoresSafeArea()
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "cloud.sun.bolt.fill")
                .font(.system(size: 42))
                .foregroundStyle(.white.opacity(0.92))

            Text("Weather ready")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)

            Text("Search for a city or use your current location to load live weather.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.82))
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial.opacity(0.35), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }
}
