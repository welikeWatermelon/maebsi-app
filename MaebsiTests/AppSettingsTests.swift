import Foundation
@testable import Maebsi
import Testing

@MainActor
struct AppSettingsTests {
    @Test
    func `앱을 다시 켜도 고른 값이 남는다`() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let settings = AppSettings(defaults: defaults)
        settings.category = .casual
        settings.alarm = Alarm(isOn: true, hour: 8, minute: 25)

        let reopened = AppSettings(defaults: defaults)
        #expect(reopened.category == .casual)
        #expect(reopened.alarm == Alarm(isOn: true, hour: 8, minute: 25))
    }

    @Test
    func `처음에는 미니멀이고 알림은 꺼져 있다`() {
        let settings = AppSettings.empty()
        #expect(settings.category == .minimal)
        #expect(settings.alarm == Alarm(isOn: false, hour: 7, minute: 0))
    }
}
