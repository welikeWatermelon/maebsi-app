import SwiftUI

@main
struct MaebsiApp: App {
    private let service = LiveRecommendationService(client: APIClient(baseURL: AppConfiguration.apiBaseURL))

    var body: some Scene {
        WindowGroup {
            TodayView(viewModel: TodayViewModel(service: service))
        }
    }
}
