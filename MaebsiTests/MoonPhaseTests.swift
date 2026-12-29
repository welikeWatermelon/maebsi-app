@testable import Maebsi
import Testing

struct MoonPhaseTests {
    /// 2026년 1월 3일이 보름, 1월 19일이 그믐이었다.
    @Test
    func `보름을 알아본다`() {
        let phase = MoonPhase(on: CalendarDate(year: 2026, month: 1, day: 3))
        #expect(phase.isFull)
        #expect(phase.terminator < -0.98)
    }

    @Test
    func `그믐은 거의 다 어둡다`() {
        let phase = MoonPhase(on: CalendarDate(year: 2026, month: 1, day: 19))
        #expect(!phase.isFull)
        #expect(phase.terminator > 0.98)
    }

    @Test
    func `보름이 지나면 왼쪽이 밝다`() {
        #expect(!MoonPhase(on: CalendarDate(year: 2026, month: 1, day: 26)).isWaning)
        #expect(MoonPhase(on: CalendarDate(year: 2026, month: 1, day: 10)).isWaning)
    }
}
