import SwiftUI

/// 메인 화면. 옷 한 벌을 크게 보여주고, 옆으로 밀어 날짜를 넘긴다.
struct DayView: View {
    @Bindable var viewModel: DayViewModel
    let onOpenAlarm: () -> Void
    let onOpenCalendar: () -> Void

    @State private var isDropping = false

    var body: some View {
        GeometryReader { proxy in
            let isShort = proxy.size.height < 700
            VStack(alignment: .leading, spacing: 0) {
                DayHeader(
                    date: viewModel.selectedDate,
                    isToday: viewModel.isToday,
                    onGoToday: { viewModel.select(viewModel.today) },
                )
                content(isShort: isShort)
                footer
                Text(sourceLine)
                    .textStyle(.caption)
                    .foregroundStyle(AppColor.captionText)
                    .padding(.horizontal, Layout.margin)
                    .padding(.top, 8)
                    // 홈 막대가 있는 폰에서는 막대 옆까지 내려 쓴다.
                    .padding(.bottom, proxy.safeAreaInsets.bottom > 0 ? -8 : 22)
            }
            .padding(.top, isShort ? 6 : 10)
        }
        .task(id: viewModel.selection) { await viewModel.load() }
        .onChange(of: viewModel.category) { isDropping = true }
        .onChange(of: viewModel.selectedDate) { isDropping = false }
    }

    @ViewBuilder
    private func content(isShort: Bool) -> some View {
        switch viewModel.state {
        case .loading, .loaded:
            OutfitStage(viewModel: viewModel, isDropping: isDropping, onMove: viewModel.move(by:))
                .padding(.top, isShort ? 4 : 16)
            DayDescription(state: viewModel.state, isToday: viewModel.isToday)
                .padding(.top, isShort ? 6 : 14)
                .padding(.bottom, isShort ? 20 : 48)
        case .missing where viewModel.isToday:
            StatusMessage(
                title: "오늘 옷차림을\n준비하고 있어요",
                detail: "준비되면 이 자리에 보여드려요. 지난 옷차림은 캘린더에서 볼 수 있어요.",
            )
        case .missing:
            StatusMessage(title: "이날의 옷차림이\n없어요", detail: "캘린더에서 다른 날을 골라 주세요.")
        case .failed:
            StatusMessage(
                title: "옷차림을\n불러오지 못했어요",
                detail: "인터넷 연결을 확인하고 다시 시도해 주세요.",
                onRetry: { Task { await viewModel.retry() } },
            )
        }
    }

    private var sourceLine: String {
        guard case let .loaded(recommendation) = viewModel.state else { return "날씨 기상청" }
        return recommendation.sourceLine
    }

    private var footer: some View {
        HStack(spacing: 0) {
            CategoryPicker(selection: $viewModel.category)
            Spacer()
            IconButton(title: "아침 알림 시간", systemImage: "bell", action: onOpenAlarm)
            IconButton(title: "캘린더 열기", systemImage: "calendar", action: onOpenCalendar)
        }
        .padding(.horizontal, 10)
    }
}

private struct DayHeader: View {
    let date: CalendarDate
    let isToday: Bool
    let onGoToday: () -> Void

    var body: some View {
        HStack {
            Text(isToday ? "오늘" : date.shortName)
                .textStyle(.date)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if !isToday {
                Button(action: onGoToday) {
                    Text("오늘로")
                        .underline()
                        .textStyle(.link)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 44)
        .padding(.horizontal, Layout.margin)
    }
}

/// 옷 이름과 기온
private struct DayDescription: View {
    let state: DayViewModel.DayState
    let isToday: Bool

    private var recommendation: Recommendation? {
        guard case let .loaded(recommendation) = state else { return nil }
        return recommendation
    }

    private var itemText: String {
        guard let recommendation else { return "" }
        return recommendation.image == nil
            ? "\(isToday ? "오늘은" : "이날은") 옷 사진을 준비하지 못해서 색과 이름으로 알려드려요."
            : recommendation.itemNames
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(itemText)
                .textStyle(.itemNames)
                .lineLimit(2)
                .frame(minHeight: 50, alignment: .topLeading)
            Text(recommendation?.weatherLine ?? " ")
                .textStyle(.body)
                .foregroundStyle(AppColor.secondaryText)
        }
        .padding(.horizontal, Layout.margin)
    }
}
