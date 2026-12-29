import Foundation

/// 하루의 날씨와 추천 옷차림. 서버의 GET /v1/recommendations/{date} 응답과 같은 모양이다.
nonisolated struct Recommendation: Decodable, Equatable {
    let date: CalendarDate
    let weather: Weather
    let outfit: Outfit
    /// 맞는 사진이 없는 날은 nil. 옷 색과 이름으로 보여준다.
    let image: OutfitImage?
}

nonisolated struct Weather: Decodable, Equatable {
    let periods: [PeriodWeather]
    let source: String
}

nonisolated struct PeriodWeather: Decodable, Equatable {
    let period: DayPeriod
    let temperature: Int
    let precipitation: Precipitation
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

nonisolated enum Precipitation: String, Decodable {
    case none = "NONE"
    case rain = "RAIN"
    case sleet = "SLEET"
    case snow = "SNOW"
}

nonisolated enum Sky: String, Decodable {
    case clear = "CLEAR"
    case cloudy = "CLOUDY"
    case overcast = "OVERCAST"
}

nonisolated struct Outfit: Decodable, Equatable {
    let items: [OutfitItem]
}

nonisolated struct OutfitItem: Decodable, Equatable {
    let name: String
    /// 대표 색. 예: #28324A
    let color: String
}

nonisolated struct OutfitImage: Decodable, Equatable {
    let url: URL
}
