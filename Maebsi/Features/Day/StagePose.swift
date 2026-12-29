import SwiftUI

/// 옷 한 벌이 놓이는 모양. 가운데에서 멀수록 작고 흐리다.
struct StagePose {
    /// 가운데에서 떨어진 정도. 0은 고른 날, -1은 전날, 1은 다음 날.
    let position: Double

    private var distance: Double {
        min(1, abs(position))
    }

    var scale: Double {
        1 - 0.3 * distance
    }

    var opacity: Double {
        max(0, 1 - 0.58 * distance - max(0, abs(position) - 1))
    }

    /// 글자는 옆에 걸쳐 보이면 지저분해서 가운데를 벗어나면 바로 사라진다.
    var listOpacity: Double {
        max(0, 1 - 2 * distance)
    }

    var angle: Angle {
        .degrees(5 * position)
    }
}

/// 화면 크기에 맞춘 옷 사진 크기와 옆 옷까지의 거리
struct StageSize {
    let photo: CGSize
    let spacing: CGFloat
    /// 사진이 없는 날 색과 이름 목록의 너비
    let listWidth: CGFloat

    init(stage: CGSize) {
        let height = min(stage.height - 16, (stage.width - 42) / Layout.photoAspectRatio)
        photo = CGSize(width: max(0, height * Layout.photoAspectRatio), height: max(0, height))
        // 시안의 두 크기(사진 348에 250, 276에 222)를 지나는 값
        spacing = 115 + photo.width * 0.389
        listWidth = max(0, stage.width - 2 * Layout.margin)
    }
}
