import SwiftUI

/// 지난 옷차림. 날짜마다 옷, 해, 달 중 하나를 보여준다.
struct CalendarView: View {
    @State var viewModel: CalendarViewModel
    let onSelect: (CalendarDate) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            weekdayRow
            if viewModel.sections.isEmpty, viewModel.hasFailed {
                StatusMessage(
                    title: "캘린더를\n불러오지 못했어요",
                    detail: "인터넷 연결을 확인하고 다시 시도해 주세요.",
                    onRetry: { Task { await viewModel.loadNextMonth() } },
                )
            } else {
                months
            }
        }
        .padding(.top, 6)
        .overlay(alignment: .bottom) {
            ContentPicker(selection: $viewModel.content)
                .padding(.bottom, 12)
        }
    }

    private var header: some View {
        HStack {
            Text("그날의 \(viewModel.content.name)")
                .textStyle(.calendarTitle)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            IconButton(title: "캘린더 닫기", systemImage: "xmark", action: onClose)
        }
        .padding(.leading, Layout.margin)
        .padding(.trailing, 8)
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            ForEach(CalendarDate.weekdayNames, id: \.self) { name in
                Text(name)
                    .textStyle(.dayNumber)
                    .foregroundStyle(AppColor.captionText)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, Layout.calendarMargin)
        .padding(.vertical, 6)
        .accessibilityHidden(true)
    }

    private var months: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 22) {
                ForEach(viewModel.sections) { section in
                    MonthGrid(
                        section: section,
                        today: viewModel.today,
                        content: viewModel.content,
                        onSelect: onSelect,
                    )
                }
                // 이 자리가 보이면 지난달을 이어서 받는다.
                Color.clear
                    .frame(height: 1)
                    .task(id: viewModel.sections.count) { await viewModel.loadNextMonth() }
            }
            .padding(.horizontal, Layout.calendarMargin)
            .padding(.bottom, 84)
        }
        .scrollIndicators(.hidden)
    }
}

private struct MonthGrid: View {
    let section: CalendarViewModel.MonthSection
    let today: CalendarDate
    let content: CalendarViewModel.Content
    let onSelect: (CalendarDate) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    private var title: String {
        let isThisYear = section.month.year == today.year
        return isThisYear ? "\(section.month.month)월" : "\(section.month.year)년 \(section.month.month)월"
    }

    private var blankCount: Int {
        section.month.firstDate.weekdayIndex
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .textStyle(.section)
                .padding(.leading, 6)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(0 ..< blankCount, id: \.self) { _ in Color.clear }
                ForEach(section.month.dates, id: \.self) { date in
                    DayCell(
                        date: date,
                        record: section.records[date],
                        isToday: date == today,
                        content: content,
                        popDelay: popDelay(for: date),
                    ) { onSelect(date) }
                }
            }
        }
    }

    /// 왼쪽 위부터 차례로 튀어나온다.
    private func popDelay(for date: CalendarDate) -> Double {
        let index = blankCount + date.day - 1
        return Double(index / 7) * Motion.popRowDelay + Double(index % 7) * Motion.popColumnDelay
    }
}
