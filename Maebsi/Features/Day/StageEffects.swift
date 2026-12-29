import SwiftUI

/// 새 옷이 위에서 기울어 떨어진다.
struct DropEffect: ViewModifier {
    let isActive: Bool

    @State private var hasLanded = false
    @Environment(\.accessibilityReduceMotion) private var isMotionReduced

    func body(content: Content) -> some View {
        let isInAir = isActive && !isMotionReduced && !hasLanded
        content
            .rotationEffect(isInAir ? -Motion.dropAngle : .zero)
            .offset(y: isInAir ? -Motion.dropHeight : 0)
            .opacity(isInAir ? 0 : 1)
            .onAppear { withAnimation(Motion.drop) { hasLanded = true } }
    }
}

/// 가운데 옷이 천천히 떠다닌다. 위아래와 기울기의 박자가 달라서 같은 모양이 되풀이되지 않는다.
@Animatable
struct FloatingEffect: ViewModifier {
    /// 0이면 멈춰 있고 1이면 다 떠다닌다. 날짜를 넘기면 서서히 바뀐다.
    var strength: Double

    func body(content: Content) -> some View {
        TimelineView(.animation(paused: strength == 0)) { timeline in
            let seconds = timeline.date.timeIntervalSinceReferenceDate
            content
                .offset(y: sin(seconds * Motion.floatSpeed) * Motion.floatHeight * strength)
                .rotationEffect(Motion.swayAngle * sin(seconds * Motion.swaySpeed) * strength)
        }
    }
}

/// 폰을 기울인 쪽으로 옷이 살짝 돈다.
struct TiltEffect: ViewModifier {
    let tilt: Tilt

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(Motion.horizontalTiltAngle * tilt.horizontal, axis: (x: 0, y: 1, z: 0))
            .rotation3DEffect(Motion.verticalTiltAngle * -tilt.vertical, axis: (x: 1, y: 0, z: 0))
            .animation(Motion.tilt, value: tilt)
    }
}
