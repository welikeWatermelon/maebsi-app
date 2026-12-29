import SwiftUI

/// 검은 바탕의 알약 모양 버튼
struct PrimaryButton: View {
    let title: String
    var isFullWidth = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .textStyle(.button)
                .foregroundStyle(AppColor.background)
                .padding(.horizontal, 30)
                .frame(maxWidth: isFullWidth ? .infinity : nil, minHeight: 54)
                .background(AppColor.text, in: .capsule)
        }
        .buttonStyle(.plain)
    }
}
