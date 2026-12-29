import SwiftUI

/// 옷, 해, 달 중 하나를 고르는 알약 모양 버튼. 흰 바탕이 고른 쪽으로 옮겨 간다.
struct ContentPicker: View {
    @Binding var selection: CalendarViewModel.Content

    @Namespace private var namespace
    @Environment(\.accessibilityReduceMotion) private var isMotionReduced

    var body: some View {
        HStack(spacing: 0) {
            ForEach(CalendarViewModel.Content.allCases) { content in
                let isSelected = content == selection
                Button { select(content) } label: {
                    Text(content.name)
                        .textStyle(.button)
                        .foregroundStyle(isSelected ? AppColor.text : AppColor.secondaryText)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background {
                            if isSelected {
                                thumb
                            }
                        }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .frame(width: 240, height: 52)
        .background(AppColor.controlBackground, in: .capsule)
    }

    private var thumb: some View {
        Capsule()
            .fill(AppColor.background)
            .shadow(color: AppColor.text.opacity(0.14), radius: 2, y: 1)
            .matchedGeometryEffect(id: "thumb", in: namespace)
    }

    private func select(_ content: CalendarViewModel.Content) {
        withAnimation(isMotionReduced ? nil : Motion.picker) { selection = content }
    }
}
