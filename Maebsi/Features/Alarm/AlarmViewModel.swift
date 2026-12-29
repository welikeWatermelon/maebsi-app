import Observation

@Observable
final class AlarmViewModel {
    /// 알림을 켜려 했지만 폰 설정에서 막혀 있다.
    private(set) var isBlocked = false

    private let settings: AppSettings
    private let permission: any NotificationPermission

    init(settings: AppSettings, permission: any NotificationPermission) {
        self.settings = settings
        self.permission = permission
    }

    var isOn: Bool {
        settings.alarm.isOn
    }

    var hour: Int {
        get { settings.alarm.hour }
        set { settings.alarm.hour = newValue }
    }

    var minute: Int {
        get { settings.alarm.minute }
        set { settings.alarm.minute = newValue }
    }

    var message: String {
        if isBlocked {
            return "폰 설정에서 맵시 알림을 허용하면 켤 수 있어요"
        }
        guard isOn else { return "알림을 켜면 아침마다 옷차림을 보내드려요" }
        return "매일 \(settings.alarm.timeText)에 \(settings.category.name) 옷차림을 보내드려요"
    }

    /// 앱을 열 때가 아니라 알림을 처음 켤 때 권한을 물어본다.
    func setOn(_ isOn: Bool) async {
        let isAllowed = isOn ? await permission.request() : true
        isBlocked = !isAllowed
        settings.alarm.isOn = isOn && isAllowed
    }
}
