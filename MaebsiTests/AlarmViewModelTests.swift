@testable import Maebsi
import Testing

@MainActor
struct AlarmViewModelTests {
    private let settings = AppSettings.empty()

    private func makeViewModel(isAllowed: Bool) -> AlarmViewModel {
        AlarmViewModel(settings: settings, permission: StubPermission(isAllowed: isAllowed))
    }

    @Test
    func `켜면 고른 시각과 스타일을 알려준다`() async {
        let viewModel = makeViewModel(isAllowed: true)
        await viewModel.setOn(true)
        viewModel.hour = 11
        viewModel.minute = 5
        #expect(viewModel.isOn)
        #expect(viewModel.message == "매일 11:05에 미니멀 옷차림을 보내드려요")
    }

    @Test
    func `폰에서 막혀 있으면 켜지지 않고 방법을 알려준다`() async {
        let viewModel = makeViewModel(isAllowed: false)
        await viewModel.setOn(true)
        #expect(!viewModel.isOn)
        #expect(viewModel.isBlocked)
    }

    @Test
    func `고를 수 있는 시각은 6시부터 11시 55분까지 5분 단위다`() {
        #expect(Alarm.hours == [6, 7, 8, 9, 10, 11])
        #expect(Alarm.minutes.count == 12)
        #expect(Alarm.minutes.last == 55)
    }
}

private struct StubPermission: NotificationPermission {
    let isAllowed: Bool

    func request() async -> Bool {
        isAllowed
    }
}
