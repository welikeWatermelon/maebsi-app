import Foundation
@testable import Maebsi
import Testing

@MainActor
struct DayViewModelTests {
    private let today = CalendarDate(year: 2027, month: 1, day: 15)
    private let settings = AppSettings.empty()

    private func makeViewModel(_ service: StubService = StubService()) -> DayViewModel {
        DayViewModel(service: service, settings: settings, getToday: { today })
    }

    @Test
    func `오늘을 먼저 받고 전날도 미리 받는다`() async {
        var requested: [CalendarDate] = []
        let viewModel = makeViewModel(StubService(fetchDay: { date, _ in
            requested.append(date)
            return .stub(on: date)
        }))
        await viewModel.load()
        #expect(requested == [today, today.adding(days: -1)])
        #expect(viewModel.state == .loaded(.stub(on: today)))
    }

    @Test
    func `받아 둔 날은 다시 받지 않는다`() async {
        var count = 0
        let viewModel = makeViewModel(StubService(fetchDay: { date, _ in
            count += 1
            return .stub(on: date)
        }))
        await viewModel.load()
        await viewModel.load()
        #expect(count == 2)
    }

    @Test
    func `오늘보다 뒤로는 갈 수 없다`() {
        let viewModel = makeViewModel()
        viewModel.move(by: 1)
        #expect(viewModel.selectedDate == today)
        #expect(viewModel.stageDates.last == today)
    }

    @Test
    func `기록이 없는 날로는 갈 수 없다`() async {
        let viewModel = makeViewModel(StubService(fetchDay: { date, _ in
            guard date == today else { throw RecommendationMissingError() }
            return .stub(on: date)
        }))
        await viewModel.load()
        viewModel.move(by: -1)
        #expect(viewModel.selectedDate == today)
    }

    @Test
    func `스타일을 바꾸면 그 스타일로 받고 저장한다`() async {
        var requested: [OutfitCategory] = []
        let viewModel = makeViewModel(StubService(fetchDay: { date, category in
            requested.append(category)
            return .stub(on: date)
        }))
        viewModel.category = .casual
        await viewModel.load()
        #expect(requested == [.casual, .casual])
        #expect(settings.category == .casual)
    }

    @Test
    func `실패한 뒤 다시 시도하면 보여준다`() async {
        var isOnline = false
        let viewModel = makeViewModel(StubService(fetchDay: { date, _ in
            guard isOnline else { throw URLError(.notConnectedToInternet) }
            return .stub(on: date)
        }))
        await viewModel.load()
        #expect(viewModel.state == .failed)

        isOnline = true
        await viewModel.retry()
        #expect(viewModel.state == .loaded(.stub(on: today)))
    }

    @Test
    func `취소된 요청의 결과는 버린다`() async {
        let viewModel = makeViewModel()
        let task = Task { await viewModel.load() }
        task.cancel()
        await task.value
        #expect(viewModel.state == .loading)
    }

    @Test
    func `새벽에 준비 중이던 오늘은 앱으로 돌아오면 다시 받는다`() async {
        var isReady = false
        let viewModel = makeViewModel(StubService(fetchDay: { date, _ in
            guard isReady else { throw RecommendationMissingError() }
            return .stub(on: date)
        }))
        await viewModel.load()
        #expect(viewModel.state == .missing)

        isReady = true
        await viewModel.refresh()
        #expect(viewModel.state == .loaded(.stub(on: today)))
    }

    @Test
    func `돌아왔을 때 인터넷이 끊겨 있어도 보던 옷은 남긴다`() async {
        var isOnline = true
        let viewModel = makeViewModel(StubService(fetchDay: { date, _ in
            guard isOnline else { throw URLError(.notConnectedToInternet) }
            return .stub(on: date)
        }))
        await viewModel.load()
        isOnline = false
        await viewModel.refresh()
        #expect(viewModel.state == .loaded(.stub(on: today)))
    }

    @Test
    func `밤사이 날이 바뀌면 새 오늘로 옮긴다`() async {
        var now = today
        let viewModel = DayViewModel(service: StubService(), settings: settings, getToday: { now })
        now = today.adding(days: 1)
        await viewModel.refresh()
        #expect(viewModel.isToday)
        #expect(viewModel.selectedDate == now)
    }
}
