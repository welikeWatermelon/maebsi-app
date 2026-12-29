import Foundation
import Observation

/// 앱을 껐다 켜도 남는 설정. 화면들이 같은 것을 나눠 쓴다.
@Observable
final class AppSettings {
    var category: OutfitCategory {
        didSet { defaults.set(category.rawValue, forKey: Key.category) }
    }

    var alarm: Alarm {
        didSet {
            defaults.set(alarm.isOn, forKey: Key.alarmIsOn)
            defaults.set(alarm.hour, forKey: Key.alarmHour)
            defaults.set(alarm.minute, forKey: Key.alarmMinute)
        }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        category = defaults.string(forKey: Key.category).flatMap(OutfitCategory.init(rawValue:)) ?? .minimal
        alarm = Self.readAlarm(from: defaults)
    }

    private static func readAlarm(from defaults: UserDefaults) -> Alarm {
        let isSaved = defaults.object(forKey: Key.alarmHour) != nil
        guard isSaved else { return Alarm() }
        return Alarm(
            isOn: defaults.bool(forKey: Key.alarmIsOn),
            hour: defaults.integer(forKey: Key.alarmHour),
            minute: defaults.integer(forKey: Key.alarmMinute),
        )
    }

    private enum Key {
        static let category = "category"
        static let alarmIsOn = "alarmIsOn"
        static let alarmHour = "alarmHour"
        static let alarmMinute = "alarmMinute"
    }
}
