/// 추천을 가져오는 곳. 테스트에서 가짜로 바꿔 끼운다.
protocol RecommendationService {
    /// 그날의 추천이 없으면 RecommendationMissingError를 던진다.
    func fetchRecommendation(on date: CalendarDate, category: OutfitCategory) async throws -> Recommendation

    /// 추천이 있는 날만 날짜 순서대로 준다.
    func fetchRecords(in month: CalendarMonth, category: OutfitCategory) async throws -> [DayRecord]
}

struct RecommendationMissingError: Error {}

struct LiveRecommendationService: RecommendationService {
    let client: APIClient

    func fetchRecommendation(on date: CalendarDate, category: OutfitCategory) async throws -> Recommendation {
        do {
            return try await client.get("v1/recommendations/\(date.text)", query: ["category": category.rawValue])
        } catch let error as APIError where error.code == "RECOMMENDATION_NOT_READY" {
            throw RecommendationMissingError()
        }
    }

    func fetchRecords(in month: CalendarMonth, category: OutfitCategory) async throws -> [DayRecord] {
        let query = ["month": month.text, "category": category.rawValue]
        let records: MonthRecords = try await client.get("v1/recommendations", query: query)
        return records.days
    }
}
