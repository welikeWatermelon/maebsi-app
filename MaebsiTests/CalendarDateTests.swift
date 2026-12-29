import Foundation
@testable import Maebsi
import Testing

struct CalendarDateTests {
    @Test
    func `한국 시각으로 날짜를 정한다`() throws {
        // 한국은 1월 15일 오전 0시 30분, 런던은 아직 14일
        let date = try Date("2027-01-14T15:30:00Z", strategy: .iso8601)
        #expect(CalendarDate(date) == CalendarDate(year: 2027, month: 1, day: 15))
    }

    @Test
    func `달과 해를 넘겨 더한다`() {
        let date = CalendarDate(year: 2026, month: 12, day: 31)
        #expect(date.adding(days: 1).text == "2027-01-01")
        #expect(date.adding(days: -31).text == "2026-11-30")
        #expect(date.adding(days: 1).days(since: date) == 1)
    }

    @Test
    func `요일을 붙여 읽는다`() {
        #expect(CalendarDate(year: 2026, month: 12, day: 24).shortName == "12월 24일 목")
    }

    @Test(arguments: [(2027, 1, 31), (2027, 2, 28), (2028, 2, 29), (2027, 12, 31)])
    func `한 달의 날짜를 모두 준다`(year: Int, month: Int, count: Int) {
        let calendarMonth = CalendarMonth(containing: CalendarDate(year: year, month: month, day: 10))
        #expect(calendarMonth.dates.count == count)
        #expect(calendarMonth.dates.first?.day == 1)
        #expect(calendarMonth.dates.last?.day == count)
    }

    @Test
    func `1월의 지난달은 작년 12월이다`() {
        let january = CalendarMonth(containing: CalendarDate(year: 2027, month: 1, day: 1))
        #expect(january.previous.text == "2026-12")
    }
}
