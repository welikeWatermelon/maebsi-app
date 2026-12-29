import SwiftUI

/// 위아래로 굴려서 고르는 숫자
struct NumberWheel: View {
    let title: String
    let numbers: [Int]
    var digits = 1
    @Binding var selection: Int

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
        .contentMargins(.vertical, (height - Layout.wheelRowHeight) / 2, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: scrolledNumber, anchor: .center)
        .scrollIndicators(.hidden)
        .frame(width: 64, height: height)
        .mask(fade)
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityValue(text(selection))
        .accessibilityAdjustableAction { direction in
            step(by: direction == .increment ? 1 : -1)
        }
    }

    private var scrolledNumber: Binding<Int?> {
        Binding(get: { selection }, set: {
            if let number = $0 {
                selection = number
            }
        })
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
        selection = numbers[min(numbers.count - 1, max(0, index + offset))]
    }
}
