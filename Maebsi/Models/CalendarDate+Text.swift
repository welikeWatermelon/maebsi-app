nonisolated extension CalendarDate {
    static let weekdayNames = ["일", "월", "화", "수", "목", "금", "토"]

    /// 예: 12월 24일 목
    var shortName: String {
        "\(month)월 \(day)일 \(Self.weekdayNames[weekdayIndex])"
    }

    /// 화면을 읽어 주는 기능에 쓰는 이름. 예: 12월 24일 목요일
    var spokenName: String {
        "\(shortName)요일"
    }
}
