import Foundation
import Testing
@testable import Maebsi

@MainActor
struct TodayViewModelTests {
    @Test("받아온 추천을 보여준다")
    func showsRecommendation() async {
        let viewModel = TodayViewModel(service: StubService { _ in .sample })
        await viewModel.load()
        #expect(viewModel.state == .loaded(.sample))
    }

    @Test("고른 카테고리로 요청한다")
    func requestsSelectedCategory() async {
        var requested: [OutfitCategory] = []
        let viewModel = TodayViewModel(service: StubService { category in
            requested.append(category)
            return .sample
        })
        viewModel.category = .casual
        await viewModel.load()
        #expect(requested == [.casual])
    }

    @Test("아직 준비 중이면 오류가 아니라 준비 중으로 알려준다")
    func showsPreparing() async {
        let viewModel = TodayViewModel(service: StubService { _ in throw RecommendationNotReadyError() })
        await viewModel.load()
        #expect(viewModel.state == .preparing)
    }

    @Test("실패한 뒤 다시 시도하면 보여준다")
    func recoversAfterRetry() async {
        var isOnline = false
        let viewModel = TodayViewModel(service: StubService { _ in
            guard isOnline else { throw URLError(.notConnectedToInternet) }
            return .sample
        })
        await viewModel.load()
        #expect(viewModel.state == .failed)

        isOnline = true
        await viewModel.load()
        #expect(viewModel.state == .loaded(.sample))
    }

    @Test("취소된 요청의 결과는 버린다")
    func ignoresCancelledResult() async {
        let viewModel = TodayViewModel(service: StubService { _ in .sample })
        let task = Task { await viewModel.load() }
        task.cancel()
        await task.value
        #expect(viewModel.state == .loading)
    }
}

private struct StubService: RecommendationService {
    let fetch: (OutfitCategory) throws -> Recommendation

    func fetchToday(category: OutfitCategory) async throws -> Recommendation {
        try fetch(category)
    }
}
