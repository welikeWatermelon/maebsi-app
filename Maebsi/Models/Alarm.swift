nonisolated struct Alarm: Equatable {
    static let hours = Array(6 ... 11)
    static let minutes = Array(stride(from: 0, to: 60, by: 5))

    var isOn = false
    var hour = 7
    var minute = 0

    /// 예: 7:05
    var timeText: String {
        "\(hour):\(minute < 10 ? "0" : "")\(minute)"
    }
}
