#if DEBUG
    import Foundation

    extension Recommendation {
        /// 미리보기와 테스트에서 쓰는 예시
        nonisolated static let sample = Recommendation(
            date: "2027-01-15",
            category: .minimal,
            weather: Weather(
                periods: [
                    PeriodWeather(period: .morning, temperature: -6),
                    PeriodWeather(period: .day, temperature: 1),
                    PeriodWeather(period: .evening, temperature: -2),
                ],
                source: "기상청",
            ),
            outfit: Outfit(
                summary: "저녁에 눈 소식이 있어요. 차콜 울 코트에 블랙 방수 부츠를 추천해요.",
                items: [OutfitItem(name: "차콜 울 코트"), OutfitItem(name: "블랙 방수 부츠")],
            ),
            image: nil,
        )
    }
#endif
