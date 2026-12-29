import SwiftUI

/// 메인 화면과 캘린더를 오가고, 알림 창을 띄운다.
struct RootView: View {
    let service: any RecommendationService
    let settings: AppSettings

    @State private var dayViewModel: DayViewModel
    @State private var isCalendarOpen = false
    @State private var isAlarmOpen = false
    @Environment(\.scenePhase) private var scenePhase

    init(service: any RecommendationService, settings: AppSettings) {
        self.service = service
        self.settings = settings
        _dayViewModel = State(initialValue: DayViewModel(
            service: service,
            settings: settings,
            getToday: { CalendarDate(.now) },
        ))
    }

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()
            if isCalendarOpen {
                calendar
            } else {
                DayView(
                    viewModel: dayViewModel,
                    onOpenAlarm: { isAlarmOpen = true },
                    onOpenCalendar: { isCalendarOpen = true },
                )
            }
        }
        .foregroundStyle(AppColor.text)
        // 한 화면에 다 보여야 하는 구성이라 아주 큰 글자는 여기까지만 키운다.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .sheet(isPresented: $isAlarmOpen) {
            AlarmSheet(viewModel: AlarmViewModel(settings: settings, permission: SystemNotificationPermission()))
                .foregroundStyle(AppColor.text)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            guard oldPhase == .background, newPhase != .background else { return }
            Task { await dayViewModel.refresh() }
        }
    }

    private var calendar: some View {
        CalendarView(
            viewModel: CalendarViewModel(
                service: service,
                category: settings.category,
                today: dayViewModel.today,
            ),
            onSelect: { date in
                dayViewModel.select(date)
                isCalendarOpen = false
            },
            onClose: { isCalendarOpen = false },
        )
    }
}
