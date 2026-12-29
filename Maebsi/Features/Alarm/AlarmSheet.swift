import SwiftUI

struct AlarmSheet: View {
    @State var viewModel: AlarmViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: isOn) {
                Text("아침 알림")
                    .textStyle(.sheetTitle)
            }
            .tint(AppColor.text)
            message
                .padding(.top, 4)
            timeWheels
                .padding(.top, 14)
            PrimaryButton(title: "완료", isFullWidth: true) { dismiss() }
                .padding(.top, 18)
        }
        .padding(.horizontal, Layout.margin)
        .padding(.top, 26)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(Layout.alarmSheetHeight)])
        .presentationCornerRadius(30)
        .presentationBackground(AppColor.background)
    }

    private var isOn: Binding<Bool> {
        Binding(get: { viewModel.isOn }, set: { isOn in Task { await viewModel.setOn(isOn) } })
    }

    @ViewBuilder
    private var message: some View {
        if viewModel.isBlocked, let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            Button { openURL(settingsURL) } label: {
                Text(viewModel.message)
                    .underline()
                    .textStyle(.body)
            }
            .buttonStyle(.plain)
        } else {
            Text(viewModel.message)
                .textStyle(.body)
        }
    }

    private var timeWheels: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColor.controlBackground)
                .frame(height: Layout.wheelRowHeight)
            HStack(spacing: 14) {
                Text("오전")
                    .textStyle(.section)
                NumberWheel(title: "시", numbers: Alarm.hours, selection: $viewModel.hour)
                NumberWheel(title: "분", numbers: Alarm.minutes, digits: 2, selection: $viewModel.minute)
            }
        }
    }
}
