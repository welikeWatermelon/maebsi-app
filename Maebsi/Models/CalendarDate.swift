import Foundation

/// 한국 날짜 하루. 폰의 시간대가 달라도 서버와 같은 날을 가리킨다.
nonisolated struct CalendarDate: Hashable, Comparable {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 9 * 60 * 60) ?? .gmt
        return calendar
    }()

    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(_ date: Date) {
        let parts = Self.calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year ?? 0, month: parts.month ?? 0, day: parts.day ?? 0)
    }

    /// 서버와 주고받는 글자. 예: 2027-01-15
    var text: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// 0이 일요일
    var weekdayIndex: Int {
        Self.calendar.component(.weekday, from: noon) - 1
    }

    /// 그날 한국 시각 낮 12시
    var noon: Date {
        let parts = DateComponents(year: year, month: month, day: day, hour: 12)
        return Self.calendar.date(from: parts) ?? .distantPast
    }

    func adding(days: Int) -> Self {
        Self(noon.addingTimeInterval(Double(days) * Self.secondsPerDay))
    }

    func days(since other: Self) -> Int {
        Int((noon.timeIntervalSince(other.noon) / Self.secondsPerDay).rounded())
    }

    static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }

    private static let secondsPerDay: TimeInterval = 24 * 60 * 60
}

nonisolated extension CalendarDate: Decodable {
    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        let numbers = text.split(separator: "-").compactMap { Int($0) }
        guard numbers.count == 3 else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "날짜가 아닙니다: \(text)")
        }
        self.init(year: numbers[0], month: numbers[1], day: numbers[2])
    }
}
