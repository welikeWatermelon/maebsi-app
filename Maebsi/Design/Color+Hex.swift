import SwiftUI

extension Color {
    /// 예: #28324A. 읽을 수 없는 값이면 회색.
    init(hex: String) {
        let digits = hex.trimmingPrefix("#")
        guard digits.count == 6, let value = UInt32(digits, radix: 16) else {
            self = .gray
            return
        }
        self.init(
            red: Double(value >> 16 & 0xFF) / 255,
            green: Double(value >> 8 & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255,
        )
    }
}
