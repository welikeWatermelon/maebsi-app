nonisolated extension Recommendation {
    /// 예: 차콜 울 코트, 블랙 슬랙스. 옷 이름 중간에서 줄이 바뀌지 않게 붙는 빈칸을 쓴다.
    var itemNames: String {
        outfit.items
            .map { $0.name.replacing(" ", with: "\u{00A0}") }
            .joined(separator: ", ")
    }

    /// 예: 아침 −6°, 낮 2°, 저녁 −2°, 저녁에 눈
    var weatherLine: String {
        let temperatures = weather.periods.map { "\($0.period.name) \($0.temperature.temperatureText)" }
        return (temperatures + [precipitationText].compactMap(\.self)).joined(separator: ", ")
    }

    /// 예: 날씨 기상청, 옷 사진 AI 생성
    var sourceLine: String {
        "날씨 \(weather.source)\(image == nil ? "" : ", 옷 사진 AI 생성")"
    }

    private var precipitationText: String? {
        let wetPeriods = weather.periods.filter { $0.precipitation != .none }
        guard !wetPeriods.isEmpty else { return nil }
        let names = wetPeriods.map(\.period.name)
        let when = names.count == weather.periods.count ? "하루 종일" : "\(names.joined(separator: ", "))에"
        return "\(when) \(kindName(of: Set(wetPeriods.map(\.precipitation))))"
    }

    private func kindName(of kinds: Set<Precipitation>) -> String {
        switch kinds {
        case [.rain]: "비"
        case [.snow]: "눈"
        default: "비나 눈"
        }
    }
}
