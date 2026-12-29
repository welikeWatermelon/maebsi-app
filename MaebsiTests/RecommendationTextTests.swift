@testable import Maebsi
import Testing

struct RecommendationTextTests {
    private func recommendation(_ kinds: [Precipitation]) -> Recommendation {
        let periods = zip([DayPeriod.morning, .day, .evening], kinds).map { period, kind in
            PeriodWeather(period: period, temperature: -1, precipitation: kind)
        }
        return Recommendation(
            date: Recommendation.sample.date,
            weather: Weather(periods: periods, source: "기상청"),
            outfit: Recommendation.sample.outfit,
            image: nil,
        )
    }

    @Test
    func `기온과 눈비를 한 줄로 쓴다`() {
        #expect(Recommendation.sample.weatherLine == "아침 −6°, 낮 2°, 저녁 −2°, 저녁에 눈")
    }

    @Test(arguments: [
        ([.none, .none, .none], "저녁 −1°"),
        ([.rain, .rain, .none], "아침, 낮에 비"),
        ([.rain, .rain, .rain], "하루 종일 비"),
        ([.none, .rain, .snow], "낮, 저녁에 비나 눈"),
        ([.none, .none, .sleet], "저녁에 비나 눈"),
    ] as [([Precipitation], String)])
    func `눈비가 오는 때만 덧붙인다`(kinds: [Precipitation], ending: String) {
        #expect(recommendation(kinds).weatherLine.hasSuffix(ending))
    }

    @Test
    func `옷 이름 중간에서는 줄이 바뀌지 않는다`() {
        #expect(Recommendation.sample.itemNames.hasPrefix("네이비\u{00A0}울\u{00A0}코트, "))
    }

    @Test
    func `사진이 없으면 AI 생성이라고 쓰지 않는다`() {
        #expect(Recommendation.sample.sourceLine == "날씨 기상청")
    }
}
