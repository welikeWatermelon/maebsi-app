#if DEBUG
    import Foundation

    extension Recommendation {
        /// 미리보기와 테스트에서 쓰는 예시
        nonisolated static let sample = Recommendation(
            date: CalendarDate(year: 2027, month: 1, day: 15),
            weather: Weather(
                periods: [
                    PeriodWeather(period: .morning, temperature: -6, precipitation: .none),
                    PeriodWeather(period: .day, temperature: 2, precipitation: .none),
                    PeriodWeather(period: .evening, temperature: -2, precipitation: .snow),
                ],
                source: "기상청",
            ),
            outfit: Outfit(items: [
                OutfitItem(name: "네이비 울 코트", color: "#28324A"),
                OutfitItem(name: "아이보리 터틀넥 니트", color: "#EDE6D6"),
                OutfitItem(name: "블랙 방수 부츠", color: "#1E1F22"),
            ]),
            image: nil,
        )
    }
#endif
