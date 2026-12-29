import Observation

/// 하루 화면의 상태. 고른 날과 앞뒤 하루의 추천을 들고 있어서 넘길 때 끊기지 않는다.
@Observable
final class DayViewModel {
    enum DayState: Equatable {
        case loading
        case loaded(Recommendation)
        /// 추천이 없는 날. 오늘이면 아직 준비 중이라는 뜻이다.
        case missing
        case failed
    }

    struct Selection: Hashable {
        var date: CalendarDate
        var category: OutfitCategory
    }

    private(set) var today: CalendarDate
    private(set) var selectedDate: CalendarDate

    private var states: [Selection: DayState] = [:]
    private let service: any RecommendationService
    private let settings: AppSettings
    private let getToday: () -> CalendarDate

    init(service: any RecommendationService, settings: AppSettings, getToday: @escaping () -> CalendarDate) {
        self.service = service
        self.settings = settings
        self.getToday = getToday
        let today = getToday()
        self.today = today
        selectedDate = today
    }

    var category: OutfitCategory {
        get { settings.category }
        set { settings.category = newValue }
    }

    var selection: Selection {
        Selection(date: selectedDate, category: category)
    }

    var isToday: Bool {
        selectedDate == today
    }

    var state: DayState {
        state(on: selectedDate)
    }

    /// 화면에 올려 두는 날. 이틀 앞뒤까지 두면 넘기는 동안 새 옷이 갑자기 나타나지 않는다.
    var stageDates: [CalendarDate] {
        (-2 ... 2).map { selectedDate.adding(days: $0) }.filter { $0 <= today }
    }

    func state(on date: CalendarDate) -> DayState {
        states[Selection(date: date, category: category)] ?? .loading
    }

    func hasPhoto(on date: CalendarDate) -> Bool {
        guard case let .loaded(recommendation) = state(on: date) else { return false }
        return recommendation.image != nil
    }

    /// 오늘보다 뒤이거나 기록이 없는 날로는 갈 수 없다.
    func canMove(by days: Int) -> Bool {
        let target = selectedDate.adding(days: days)
        return target <= today && state(on: target) != .missing
    }

    func move(by days: Int) {
        guard canMove(by: days) else { return }
        selectedDate = selectedDate.adding(days: days)
    }

    func select(_ date: CalendarDate) {
        selectedDate = min(date, today)
    }

    /// 고른 날을 먼저, 그다음 앞뒤 하루를 받는다.
    func load() async {
        for days in [0, -1, 1] {
            let date = selectedDate.adding(days: days)
            if date <= today {
                await loadIfNeeded(Selection(date: date, category: category))
            }
        }
    }

    func retry() async {
        states[selection] = nil
        await load()
    }

    /// 앱으로 돌아왔을 때. 날이 바뀌었거나 새벽에 오늘 추천이 바뀌었을 수 있다.
    func refresh() async {
        let wasToday = isToday
        today = getToday()
        if wasToday {
            selectedDate = today
        }
        for category in OutfitCategory.allCases {
            await reload(Selection(date: today, category: category))
        }
        await load()
    }

    private func loadIfNeeded(_ selection: Selection) async {
        switch states[selection] {
        case .loaded, .missing: return
        case .loading, .failed, nil: await reload(selection)
        }
    }

    private func reload(_ selection: Selection) async {
        let newState = await fetchState(selection)
        // 날짜나 스타일을 바꾸면 이전 요청은 취소된다. 취소로 생긴 실패를 화면에 남기지 않는다.
        guard !Task.isCancelled else { return }
        // 이미 보여주던 옷은 새로 받기에 실패해도 그대로 둔다.
        if newState == .failed, case .loaded = states[selection] {
            return
        }
        states[selection] = newState
    }

    private func fetchState(_ selection: Selection) async -> DayState {
        do {
            return try await .loaded(
                service.fetchRecommendation(on: selection.date, category: selection.category),
            )
        } catch is RecommendationMissingError {
            return .missing
        } catch {
            return .failed
        }
    }
}
