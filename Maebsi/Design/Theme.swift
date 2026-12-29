import SwiftUI

// 화면 모양을 바꿀 때 보는 파일. 색, 글자, 간격, 움직임이 모두 여기 있다.
// 값은 디자인팀의 확정 시안에서 왔다. 앱은 밝은 모양으로 고정이라 어두운 색은 없다.

enum AppColor {
    static let background = Color.white
    static let text = Color.black
    static let secondaryText = Color(hex: "#5F5F5F")
    static let captionText = Color(hex: "#737373")
    /// 고르지 않은 스타일, 기록이 없는 날
    static let disabledText = Color(hex: "#949494")
    static let controlBackground = Color(hex: "#F2F3F5")
    static let sun = Color(hex: "#FF9A2E")
    static let cloud = Color(hex: "#DDE3EB")
    static let rainCloud = Color(hex: "#B9C4D2")
    static let rain = Color(hex: "#2E62E0")
    static let snow = Color(hex: "#8FA0B5")
    static let moonLight = Color(hex: "#F1E8D2")
    static let moonShadow = Color(hex: "#2B2F37")
}

/// 글자 모양 하나. 폰에서 글자 크기를 키우면 같이 커진다.
struct TextStyle {
    enum Weight: String {
        case medium = "Pretendard-Medium"
        case semibold = "Pretendard-SemiBold"
        case bold = "Pretendard-Bold"
    }

    let size: CGFloat
    let lineHeight: CGFloat
    let weight: Weight
    /// 글자 크기에 대한 비율. -0.045는 -4.5%
    var tracking: CGFloat = -0.015

    static let date = Self(size: 32, lineHeight: 40, weight: .bold, tracking: -0.045)
    static let calendarTitle = Self(size: 28, lineHeight: 36, weight: .bold, tracking: -0.04)
    static let messageTitle = Self(size: 28, lineHeight: 37, weight: .bold, tracking: -0.045)
    static let colorItem = Self(size: 28, lineHeight: 34, weight: .bold, tracking: -0.04)
    static let wheelNumber = Self(size: 28, lineHeight: 34, weight: .bold)
    static let sheetTitle = Self(size: 26, lineHeight: 34, weight: .bold, tracking: -0.04)
    static let section = Self(size: 20, lineHeight: 26, weight: .bold, tracking: -0.03)
    static let button = Self(size: 17, lineHeight: 22, weight: .bold)
    static let itemNames = Self(size: 17, lineHeight: 25, weight: .semibold, tracking: -0.025)
    static let messageDetail = Self(size: 17, lineHeight: 25, weight: .medium)
    static let link = Self(size: 16, lineHeight: 22, weight: .semibold)
    static let body = Self(size: 15, lineHeight: 22, weight: .medium)
    static let dayNumber = Self(size: 12, lineHeight: 20, weight: .medium)
    static let todayNumber = Self(size: 12, lineHeight: 20, weight: .bold)
    static let caption = Self(size: 11, lineHeight: 14, weight: .medium)
}

enum Layout {
    static let margin: CGFloat = 20
    static let calendarMargin: CGFloat = 14
    static let buttonSize: CGFloat = 48
    static let photoAspectRatio: CGFloat = 3 / 4
    /// 이보다 많이 밀어야 날짜가 넘어간다.
    static let swipeThreshold: CGFloat = 50
    /// 화면 양끝의 이만큼을 누르면 날짜가 넘어간다.
    static let edgeTapRatio: CGFloat = 0.14
    static let calendarCellHeight: CGFloat = 88
    static let wheelRowHeight: CGFloat = 52
    static let alarmSheetHeight: CGFloat = 386
}

enum Motion {
    static let swipe = Animation.smooth(duration: 0.35)
    /// 스타일을 바꾸면 새 옷이 위에서 떨어진다.
    static let drop = Animation.timingCurve(0.2, 1.15, 0.3, 1.02, duration: 0.6)
    static let dropHeight: CGFloat = 120
    static let dropAngle = Angle.degrees(7)
    /// 가운데 옷이 떠다니는 폭과 빠르기
    static let floatHeight = 5.0
    static let floatSpeed = 1.4
    static let swayAngle = Angle.degrees(0.7)
    static let swaySpeed = 0.9
    /// 폰을 끝까지 기울였을 때 옷이 도는 각도
    static let horizontalTiltAngle = Angle.degrees(10)
    static let verticalTiltAngle = Angle.degrees(7)
    static let tilt = Animation.smooth(duration: 0.4)
    static let pop = Animation.timingCurve(0.2, 0.9, 0.3, 1.25, duration: 0.4)
    static let popColumnDelay = 0.014
    static let popRowDelay = 0.034
    static let picker = Animation.timingCurve(0.3, 1.3, 0.5, 1, duration: 0.32)
}
