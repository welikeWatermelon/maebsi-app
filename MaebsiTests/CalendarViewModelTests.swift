import Foundation
@testable import Maebsi
import Testing

@MainActor
struct CalendarViewModelTests {
    private let today = CalendarDate(year: 2027, month: 1, day: 15)

    private func makeViewModel(_ fetchMonth: @escaping (CalendarMonth) throws -> [DayRecord]) -> CalendarViewModel {
        CalendarViewModel(service: StubService(fetchMonth: fetchMonth), category: .minimal, today: today)
    }

    private func record(on date: CalendarDate) -> DayRecord {
        DayRecord(date: date, temperature: 0, sky: .clear, precipitation: .none, thumbnailURL: nil, colors: [])
    }

    @Test
    func `이번 달부터 지난달로 이어서 받는다`() async {
        let viewModel = makeViewModel { [record(on: $0.firstDate)] }
        await viewModel.loadNextMonth()
        await viewModel.loadNextMonth()
        #expect(viewModel.sections.map(\.month.text) == ["2027-01", "2026-12"])
    }

    @Test
    func `기록이 없는 지난달이 나오면 멈춘다`() async {
        var requested: [String] = []
        let viewModel = makeViewModel { month in
            requested.append(month.text)
            return month.text == "2027-01" ? [record(on: today)] : []
        }
        for _ in 0 ..< 4 {
            await viewModel.loadNextMonth()
        }
        #expect(requested == ["2027-01", "2026-12"])
        #expect(viewModel.sections.count == 1)
    }

    @Test
    func `이번 달에 기록이 없어도 지난달을 받는다`() async {
        let viewModel = makeViewModel { $0.text == "2027-01" ? [] : [record(on: $0.firstDate)] }
        await viewModel.loadNextMonth()
        await viewModel.loadNextMonth()
        #expect(viewModel.sections.count == 2)
    }

    @Test
    func `실패하면 알려주고 다시 받을 수 있다`() async {
        var isOnline = false
        let viewModel = makeViewModel { month in
            guard isOnline else { throw URLError(.notConnectedToInternet) }
            return [record(on: month.firstDate)]
        }
        await viewModel.loadNextMonth()
        #expect(viewModel.hasFailed)

        isOnline = true
        await viewModel.loadNextMonth()
        #expect(!viewModel.hasFailed)
        #expect(viewModel.sections.count == 1)
    }
}
