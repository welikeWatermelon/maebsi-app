import Foundation

/// 날짜로 계산한 달 모양. 하루 안팎의 오차가 있을 수 있다.
nonisolated struct MoonPhase: Equatable {
    /// 0은 그믐, 0.5는 보름, 1은 다시 그믐
    let progress: Double

    init(on date: CalendarDate) {
        let days = date.noon.timeIntervalSince(Self.knownNewMoon) / (24 * 60 * 60)
        let cycles = days / Self.cycleDays
        progress = cycles - cycles.rounded(.down)
    }

    var isFull: Bool {
        abs(progress - 0.5) < 0.017
    }

    /// 보름까지는 오른쪽이, 보름이 지나면 왼쪽이 밝다.
    var isWaning: Bool {
        progress > 0.5
    }

    /// 밝은 쪽 경계가 가운데에서 얼마나 떨어져 있는지. 1이면 그믐, 0이면 반달, -1이면 보름.
    var terminator: Double {
        cos(2 * .pi * progress)
    }

    /// 2000-01-06 18:14 UTC의 그믐
    private static let knownNewMoon = Date(timeIntervalSince1970: 947_182_440)
    private static let cycleDays = 29.530588
}
