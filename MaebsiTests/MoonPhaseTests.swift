@testable import Maebsi
import Testing

struct MoonPhaseTests {
    /// 실제로 2026년 12월 9일이 그믐, 12월 24일이 보름이었다.
    @Test
    func `보름을 알아본다`() {
        let phase = MoonPhase(on: CalendarDate(year: 2026, month: 12, day: 24))
        #expect(phase.isFull)
        #expect(phase.terminator < -0.98)
    }

    @Test
    func `그믐은 거의 다 어둡다`() {
        let phase = MoonPhase(on: CalendarDate(year: 2026, month: 12, day: 9))
        #expect(!phase.isFull)
        #expect(phase.terminator > 0.98)
    }

    @Test
    func `보름이 지나면 왼쪽이 밝다`() {
        #expect(!MoonPhase(on: CalendarDate(year: 2026, month: 12, day: 16)).isWaning)
        #expect(MoonPhase(on: CalendarDate(year: 2026, month: 12, day: 30)).isWaning)
    }
}
