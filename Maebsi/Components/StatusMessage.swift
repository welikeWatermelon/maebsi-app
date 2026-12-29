import SwiftUI

/// 보여줄 옷이 없을 때 그 자리에 놓는 안내
struct StatusMessage: View {
    let title: String
    let detail: String
    var onRetry: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .textStyle(.messageTitle)
            Text(detail)
                .textStyle(.messageDetail)
                .foregroundStyle(AppColor.secondaryText)
            if let onRetry {
                PrimaryButton(title: "다시 시도", action: onRetry)
                    .padding(.top, 16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding(.horizontal, Layout.margin)
    }
}
