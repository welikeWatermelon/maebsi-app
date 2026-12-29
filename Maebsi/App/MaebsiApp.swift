import SwiftUI

@main
struct MaebsiApp: App {
    private let service = LiveRecommendationService(client: APIClient(baseURL: AppConfiguration.apiBaseURL))
    @State private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            RootView(service: service, settings: settings)
        }
    }
}
