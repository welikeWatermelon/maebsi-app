import SwiftUI

struct MoonIcon: View {
    let phase: MoonPhase

    var body: some View {
        ZStack {
            Circle().fill(AppColor.moonShadow)
            LitSide(terminator: phase.terminator)
                .fill(AppColor.moonLight)
                .scaleEffect(x: phase.isWaning ? -1 : 1)
            Craters().fill(AppColor.text.opacity(0.09))
        }
        .frame(width: 38, height: 38)
        .accessibilityHidden(true)
    }
}

/// 오른쪽 가장자리부터 밝은 쪽 경계까지
private struct LitSide: Shape {
    let terminator: Double

    func path(in rect: CGRect) -> Path {
        let radius = rect.width / 2
        let heights = stride(from: -1.0, through: 1.0, by: 0.05)
        let edge = heights.map { height in
            CGPoint(x: rect.midX + radius * halfWidth(at: height), y: rect.midY + radius * height)
        }
        let boundary = heights.reversed().map { height in
            CGPoint(x: rect.midX + radius * halfWidth(at: height) * terminator, y: rect.midY + radius * height)
        }
        var path = Path()
        path.addLines(edge + boundary)
        path.closeSubpath()
        return path
    }

    /// 반지름이 1인 원에서 그 높이의 너비 절반
    private func halfWidth(at height: Double) -> Double {
        (1 - height * height).squareRoot()
    }
}

private struct Craters: Shape {
    func path(in rect: CGRect) -> Path {
        let craters: [(offset: CGPoint, radius: CGFloat)] = [
            (CGPoint(x: -6, y: -6), 4),
            (CGPoint(x: 5, y: 3), 5.5),
            (CGPoint(x: -5, y: 9), 2.6),
            (CGPoint(x: 8, y: -9), 2.4),
        ]
        var path = Path()
        for crater in craters {
            let center = CGPoint(x: rect.midX + crater.offset.x, y: rect.midY + crater.offset.y)
            path.addPath(.circle(center: center, radius: crater.radius))
        }
        return path
    }
}
