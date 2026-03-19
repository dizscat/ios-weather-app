import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel(
        weatherService: WeatherAPIService(),
        locationManager: LocationManager(),
        cache: WeatherCache()
    )

    var body: some View {
        WeatherDashboardView(viewModel: viewModel)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
