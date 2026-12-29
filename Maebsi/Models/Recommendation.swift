import Foundation

/// 하루의 날씨와 추천 옷차림. 서버의 GET /v1/recommendations/{date} 응답과 같은 모양이다.
nonisolated struct Recommendation: Decodable, Equatable {
    let date: String
    let category: OutfitCategory
    let weather: Weather
    let outfit: Outfit
    /// 맞는 사진이 없는 날은 nil. 글로만 보여준다.
    let image: OutfitImage?
}

nonisolated struct Weather: Decodable, Equatable {
    let periods: [PeriodWeather]
    let source: String
}

nonisolated struct PeriodWeather: Decodable, Equatable {
    let period: DayPeriod
    let temperature: Int
}

nonisolated enum DayPeriod: String, Decodable {
    case morning = "MORNING"
    case day = "DAY"
    case evening = "EVENING"

    var name: String {
        switch self {
        case .morning: "아침"
        case .day: "낮"
        case .evening: "저녁"
        }
    }
}

nonisolated struct Outfit: Decodable, Equatable {
    let summary: String
    let items: [OutfitItem]
}

nonisolated struct OutfitItem: Decodable, Equatable {
    let name: String
}

nonisolated struct OutfitImage: Decodable, Equatable {
    let url: URL
    let alt: String
}
