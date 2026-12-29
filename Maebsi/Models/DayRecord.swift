import Foundation

/// 캘린더의 하루. 서버의 GET /v1/recommendations?month= 응답과 같은 모양이다.
nonisolated struct DayRecord: Decodable, Equatable {
    let date: CalendarDate
    /// 낮 기온
    let temperature: Int
    let sky: Sky
    let precipitation: Precipitation
    let thumbnailURL: URL?
    /// 옷 색. 사진이 없는 날 쓴다.
    let colors: [String]

    enum CodingKeys: String, CodingKey {
        case date, temperature, sky, precipitation, colors
        case thumbnailURL = "thumbnailUrl"
    }

    var weatherName: String {
        switch (precipitation, sky) {
        case (.rain, _): "비"
        case (.snow, _), (.sleet, _): "눈"
        case (.none, .clear): "맑음"
        case (.none, _): "흐림"
        }
    }
}

nonisolated struct MonthRecords: Decodable {
    let days: [DayRecord]
}
