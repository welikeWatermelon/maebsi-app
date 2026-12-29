import SwiftUI

/// 위아래로 굴려서 고르는 숫자
struct NumberWheel: View {
    let title: String
    let numbers: [Int]
    var digits = 1
    @Binding var selection: Int

    /// 가운데 줄에 온 숫자. 처음부터 값을 주면 창이 열리는 동안 무시돼서 나타난 뒤에 맞춘다.
    @State private var centeredNumber: Int?

    private let height: CGFloat = 200

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(numbers, id: \.self) { number in
                    Text(text(number))
                        .textStyle(.wheelNumber)
                        .frame(width: 64, height: Layout.wheelRowHeight)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $centeredNumber, anchor: .center)
        .safeAreaPadding(.vertical, (height - Layout.wheelRowHeight) / 2)
        .scrollIndicators(.hidden)
        .frame(width: 64, height: height)
        .mask(fade)
        .onAppear { centeredNumber = selection }
        .onChange(of: centeredNumber) {
            if let centeredNumber {
                selection = centeredNumber
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityValue(text(selection))
        .accessibilityAdjustableAction { direction in
            step(by: direction == .increment ? 1 : -1)
        }
    }

    private var fade: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: .clear, location: 0),
                .init(color: .black, location: 0.36),
                .init(color: .black, location: 0.64),
                .init(color: .clear, location: 1),
            ],
            startPoint: .top,
            endPoint: .bottom,
        )
    }

    private func text(_ number: Int) -> String {
        number.formatted(.number.precision(.integerLength(digits...)))
    }

    private func step(by offset: Int) {
        guard let index = numbers.firstIndex(of: selection) else { return }
        centeredNumber = numbers[min(numbers.count - 1, max(0, index + offset))]
    }
}
