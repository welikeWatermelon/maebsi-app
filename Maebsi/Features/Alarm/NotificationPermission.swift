import UserNotifications

/// 알림을 보내도 되는지 물어보는 곳. 테스트에서 가짜로 바꿔 끼운다.
protocol NotificationPermission {
    /// 이미 답했으면 묻지 않고 그 답을 준다.
    func request() async -> Bool
}

struct SystemNotificationPermission: NotificationPermission {
    func request() async -> Bool {
        let center = UNUserNotificationCenter.current()
        return await (try? center.requestAuthorization(options: [.alert, .sound])) ?? false
    }
}
