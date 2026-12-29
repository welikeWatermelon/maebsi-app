import CoreMotion
import Observation

/// 폰이 기운 정도. 똑바로 들고 있으면 0, 한쪽 끝까지 기울이면 -1이나 1.
nonisolated struct Tilt: Equatable {
    static let zero = Tilt(horizontal: 0, vertical: 0)

    let horizontal: Double
    let vertical: Double
}

@Observable
final class TiltReader {
    private(set) var value = Tilt.zero

    @ObservationIgnored private lazy var motion = CMMotionManager()

    func start() {
        guard motion.isDeviceMotionAvailable, !motion.isDeviceMotionActive else { return }
        motion.deviceMotionUpdateInterval = 1.0 / 30
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let gravity = data?.gravity else { return }
            self?.update(gravityX: gravity.x, gravityY: gravity.y)
        }
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        value = .zero
    }

    /// 사람은 보통 폰을 45도쯤 세워 든다. 그 자세를 0으로 친다.
    private func update(gravityX: Double, gravityY: Double) {
        let uprightGravity = -0.7
        value = Tilt(horizontal: clamp(gravityX), vertical: clamp(gravityY - uprightGravity))
    }

    private func clamp(_ value: Double) -> Double {
        min(1, max(-1, value))
    }
}
