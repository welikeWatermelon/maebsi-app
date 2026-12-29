import SwiftUI

/// 그날 낮 날씨. 맑으면 해, 흐리면 해와 구름, 비나 눈이 오면 구름 아래에 그린다.
struct SunIcon: View {
    let sky: Sky
    let precipitation: Precipitation

    private var isWet: Bool {
        precipitation != .none
    }

    private var isCloudy: Bool {
        isWet || sky != .clear
    }

    var body: some View {
        Canvas { context, _ in
            drawSun(in: context)
            if isCloudy {
                drawCloud(in: context)
            }
            if isWet {
                drawPrecipitation(in: context)
            }
        }
        .frame(width: 46, height: 44)
        .accessibilityHidden(true)
    }

    private func drawSun(in context: GraphicsContext) {
        let sun = isCloudy
            ? Path.circle(center: CGPoint(x: 31, y: 15), radius: 9)
            : Path.circle(center: CGPoint(x: 23, y: 21), radius: 14)
        context.fill(sun, with: .color(AppColor.sun))
    }

    private func drawCloud(in context: GraphicsContext) {
        var cloud = Path.circle(center: CGPoint(x: 16, y: 25), radius: 8)
        cloud.addPath(.circle(center: CGPoint(x: 26, y: 21), radius: 10))
        cloud.addPath(.circle(center: CGPoint(x: 35, y: 26), radius: 7))
        cloud.addPath(Path(roundedRect: CGRect(x: 12, y: 25, width: 27, height: 8), cornerRadius: 4))
        context.fill(cloud, with: .color(isWet ? AppColor.rainCloud : AppColor.cloud))
    }

    private func drawPrecipitation(in context: GraphicsContext) {
        guard precipitation == .rain else {
            for center in [CGPoint(x: 17, y: 38.5), CGPoint(x: 25, y: 40.5), CGPoint(x: 33, y: 38.5)] {
                context.fill(.circle(center: center, radius: 2), with: .color(AppColor.snow))
            }
            return
        }
        for start in [18.0, 26.0, 34.0] {
            var drop = Path()
            drop.move(to: CGPoint(x: start, y: 36.5))
            drop.addLine(to: CGPoint(x: start - 1.5, y: 40.5))
            context.stroke(drop, with: .color(AppColor.rain), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        }
    }
}

nonisolated extension Path {
    static func circle(center: CGPoint, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2,
            height: radius * 2,
        ))
    }
}

#if DEBUG
    #Preview {
        HStack {
            SunIcon(sky: .clear, precipitation: .none)
            SunIcon(sky: .cloudy, precipitation: .none)
            SunIcon(sky: .overcast, precipitation: .rain)
            SunIcon(sky: .overcast, precipitation: .snow)
        }
    }
#endif
