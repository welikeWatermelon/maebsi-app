nonisolated struct CalendarMonth: Hashable {
    let year: Int
    let month: Int

    init(containing date: CalendarDate) {
        year = date.year
        month = date.month
    }

    /// 서버와 주고받는 글자. 예: 2027-01
    var text: String {
        String(firstDate.text.prefix(7))
    }

    var firstDate: CalendarDate {
        CalendarDate(year: year, month: month, day: 1)
    }

    var previous: Self {
        Self(containing: firstDate.adding(days: -1))
    }

    var dates: [CalendarDate] {
        let nextMonth = Self(containing: firstDate.adding(days: 31))
        let count = nextMonth.firstDate.days(since: firstDate)
        return (0 ..< count).map { firstDate.adding(days: $0) }
    }
}
