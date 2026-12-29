/// 추천을 가져오는 곳. 테스트에서 가짜로 바꿔 끼운다.
protocol RecommendationService {
    /// 아직 준비되지 않았으면 RecommendationNotReadyError를 던진다.
    func fetchToday(category: OutfitCategory) async throws -> Recommendation
}

struct RecommendationNotReadyError: Error {}

struct LiveRecommendationService: RecommendationService {
    let client: APIClient

    func fetchToday(category: OutfitCategory) async throws -> Recommendation {
        do {
            return try await client.get("v1/recommendations/today", query: ["category": category.rawValue])
        } catch let error as APIError where error.code == "RECOMMENDATION_NOT_READY" {
            throw RecommendationNotReadyError()
        }
    }
}
