import SwiftUI

/// 옷을 옆으로 밀어 날짜를 넘기는 자리
struct OutfitStage: View {
    let viewModel: DayViewModel
    /// 스타일을 막 바꿔서 새 옷이 떨어져야 하는지
    let isDropping: Bool
    let onMove: (Int) -> Void

    @State private var dragWidth: CGFloat = 0
    @State private var tilt = TiltReader()
    @Environment(\.accessibilityReduceMotion) private var isMotionReduced

    var body: some View {
        GeometryReader { proxy in
            let size = StageSize(stage: proxy.size)
            ZStack {
                ForEach(viewModel.stageDates, id: \.self) { date in
                    outfit(on: date, size: size)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(.rect)
            .gesture(drag(size: size))
            .simultaneousGesture(edgeTap(width: proxy.size.width))
        }
        .clipped()
        .onAppear {
            if !isMotionReduced {
                tilt.start()
            }
        }
        .onDisappear { tilt.stop() }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("outfitStage")
        .accessibilityAdjustableAction { direction in
            move(by: direction == .increment ? 1 : -1)
        }
    }

    private func outfit(on date: CalendarDate, size: StageSize) -> some View {
        let days = date.days(since: viewModel.selectedDate)
        let pose = StagePose(position: Double(days) + dragWidth / size.spacing)
        let isCenter = days == 0
        // 사진 대신 색과 이름을 보여주는 날은 읽기 쉽게 가만히 둔다.
        let hasPhoto = viewModel.hasPhoto(on: date)
        return StageOutfit(state: viewModel.state(on: date), isDropping: isDropping && isCenter)
            .frame(width: hasPhoto ? size.photo.width : size.listWidth, height: size.photo.height)
            .modifier(FloatingEffect(strength: isCenter && hasPhoto && !isMotionReduced ? 1 : 0))
            .modifier(TiltEffect(tilt: isCenter && hasPhoto ? tilt.value : .zero))
            .rotationEffect(pose.angle)
            .scaleEffect(pose.scale)
            .opacity(hasPhoto ? pose.opacity : pose.listOpacity)
            .offset(x: pose.position * size.spacing)
            .zIndex(isCenter ? 1 : 0)
            .accessibilityHidden(!isCenter)
    }

    private func drag(size: StageSize) -> some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                let width = value.translation.width
                // 갈 수 없는 쪽으로는 조금만 끌려온다.
                let resistance = viewModel.canMove(by: width > 0 ? -1 : 1) ? 1 : 0.25
                dragWidth = min(size.spacing, max(-size.spacing, width * resistance))
            }
            .onEnded { value in
                let width = value.translation.width
                let direction = width > 0 ? -1 : 1
                move(by: abs(width) >= Layout.swipeThreshold ? direction : 0)
            }
    }

    private func edgeTap(width: CGFloat) -> some Gesture {
        SpatialTapGesture()
            .onEnded { value in
                if value.location.x < width * Layout.edgeTapRatio {
                    move(by: -1)
                }
                if value.location.x > width * (1 - Layout.edgeTapRatio) {
                    move(by: 1)
                }
            }
    }

    /// 날짜와 끌린 거리를 함께 바꾸면 손을 뗀 자리에서 이어서 움직인다.
    private func move(by days: Int) {
        withAnimation(isMotionReduced ? nil : Motion.swipe) {
            if days != 0 {
                onMove(days)
            }
            dragWidth = 0
        }
    }
}

private struct StageOutfit: View {
    let state: DayViewModel.DayState
    let isDropping: Bool

    var body: some View {
        if case let .loaded(recommendation) = state {
            if let image = recommendation.image {
                OutfitPhoto(url: image.url, isDropping: isDropping)
                    .accessibilityLabel("\(recommendation.date.spokenName) 추천 옷차림: \(recommendation.itemNames)")
            } else {
                OutfitColorList(items: recommendation.outfit.items)
                    .modifier(DropEffect(isActive: isDropping))
            }
        } else {
            Color.clear
        }
    }
}
