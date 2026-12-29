import Foundation
@testable import Maebsi

/// 서버 대신 정해 둔 답을 주는 가짜
struct StubService: RecommendationService {
    var fetchDay: (CalendarDate, OutfitCategory) throws -> Recommendation = { date, _ in .stub(on: date) }
    var fetchMonth: (CalendarMonth) throws -> [DayRecord] = { _ in [] }

    func fetchRecommendation(on date: CalendarDate, category: OutfitCategory) async throws -> Recommendation {
        try fetchDay(date, category)
    }

    func fetchRecords(in month: CalendarMonth, category _: OutfitCategory) async throws -> [DayRecord] {
        try fetchMonth(month)
    }
}

extension Recommendation {
    static func stub(on date: CalendarDate) -> Recommendation {
        Recommendation(date: date, weather: sample.weather, outfit: sample.outfit, image: nil)
    }
}

extension AppSettings {
    /// 테스트마다 빈 설정에서 시작한다.
    static func empty() -> AppSettings {
        AppSettings(defaults: UserDefaults(suiteName: UUID().uuidString) ?? .standard)
    }
}
