import Observation

@Observable
final class CalendarViewModel {
    /// 날짜 칸에 보여줄 것
    enum Content: CaseIterable, Identifiable {
        case outfit, sun, moon

        var id: Self {
            self
        }

        var name: String {
            switch self {
            case .outfit: "옷"
            case .sun: "해"
            case .moon: "달"
            }
        }
    }

    struct MonthSection: Equatable, Identifiable {
        let month: CalendarMonth
        let records: [CalendarDate: DayRecord]

        var id: CalendarMonth {
            month
        }
    }

    var content = Content.outfit
    private(set) var sections: [MonthSection] = []
    private(set) var hasFailed = false
    let today: CalendarDate

    private var isFinished = false
    private var isLoading = false
    private let service: any RecommendationService
    private let category: OutfitCategory

    init(service: any RecommendationService, category: OutfitCategory, today: CalendarDate) {
        self.service = service
        self.category = category
        self.today = today
    }

    /// 다음으로 오래된 달을 받는다. 이번 달부터 시작하고, 기록이 없는 지난달이 나오면 끝이다.
    func loadNextMonth() async {
        guard !isFinished, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        let month = sections.last?.month.previous ?? CalendarMonth(containing: today)
        do {
            let records = try await service.fetchRecords(in: month, category: category)
            append(records, in: month)
            hasFailed = false
        } catch {
            hasFailed = !Task.isCancelled
        }
    }

    private func append(_ records: [DayRecord], in month: CalendarMonth) {
        if records.isEmpty, !sections.isEmpty {
            isFinished = true
            return
        }
        let recordsByDate = Dictionary(records.map { ($0.date, $0) }) { first, _ in first }
        sections.append(MonthSection(month: month, records: recordsByDate))
    }
}
