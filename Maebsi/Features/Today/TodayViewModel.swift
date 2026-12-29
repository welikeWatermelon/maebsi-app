import Observation

@Observable
final class TodayViewModel {
    enum State: Equatable {
        case loading
        case loaded(Recommendation)
        case preparing
        case failed
    }

    var category = OutfitCategory.minimal
    private(set) var state = State.loading

    private let service: any RecommendationService

    init(service: any RecommendationService) {
        self.service = service
    }

    func load() async {
        state = .loading
        let newState = await fetchState()
        // 카테고리를 바꾸면 이전 요청은 취소된다. 늦게 온 결과가 새 화면을 덮지 않게 버린다.
        guard !Task.isCancelled else { return }
        state = newState
    }

    private func fetchState() async -> State {
        do {
            return try await .loaded(service.fetchToday(category: category))
        } catch is RecommendationNotReadyError {
            return .preparing
        } catch {
            return .failed
        }
    }
}
