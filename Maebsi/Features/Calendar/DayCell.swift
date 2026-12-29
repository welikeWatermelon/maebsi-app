import SwiftUI

struct DayCell: View {
    let date: CalendarDate
    /// 기록이 없는 날은 nil. 누를 수 없다.
    let record: DayRecord?
    let isToday: Bool
    let content: CalendarViewModel.Content
    let popDelay: Double
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 2) {
                number
                if let record {
                    DayCellContent(record: record, content: content)
                        .modifier(PopEffect(delay: popDelay))
                        // 보여줄 것을 바꾸면 다시 튀어나오게 한다.
                        .id(content)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: Layout.calendarCellHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(record == nil)
        .accessibilityLabel(accessibilityText)
    }

    private var number: some View {
        Text("\(date.day)")
            .textStyle(isToday ? .todayNumber : .dayNumber)
            .foregroundStyle(numberColor)
            .padding(.horizontal, 4)
            .frame(minWidth: 22, minHeight: 22)
            .background(isToday ? AppColor.text : .clear, in: .capsule)
    }

    private var numberColor: Color {
        if isToday {
            return AppColor.background
        }
        return record == nil ? AppColor.disabledText : AppColor.text
    }

    private var accessibilityText: String {
        guard let record else { return "\(date.spokenName), 기록 없음" }
        guard content == .sun else { return date.spokenName }
        return "\(date.spokenName), 낮 \(record.temperature.temperatureText), \(record.weatherName)"
    }
}

private struct DayCellContent: View {
    let record: DayRecord
    let content: CalendarViewModel.Content

    var body: some View {
        switch content {
        case .outfit: outfit
        case .sun: sun
        case .moon: moon
        }
    }

    @ViewBuilder
    private var outfit: some View {
        if let url = record.thumbnailURL {
            AsyncImage(url: url) { photo in
                photo.resizable().scaledToFit()
            } placeholder: {
                Color.clear
            }
            .frame(width: 48, height: 64)
        } else {
            VStack(spacing: 1.5) {
                ForEach(Array(record.colors.enumerated()), id: \.offset) { _, color in
                    Circle()
                        .fill(Color(hex: color))
                        .stroke(AppColor.text.opacity(0.08))
                        .frame(width: 10, height: 10)
                }
            }
            .padding(.top, 3)
        }
    }

    private var sun: some View {
        VStack(spacing: 0) {
            SunIcon(sky: record.sky, precipitation: record.precipitation)
                .padding(.top, 3)
            Text(record.temperature.temperatureText)
                .textStyle(.caption)
        }
    }

    private var moon: some View {
        let phase = MoonPhase(on: record.date)
        return VStack(spacing: 0) {
            MoonIcon(phase: phase)
                .padding(.top, 4)
            Text(phase.isFull ? "보름" : " ")
                .textStyle(.caption)
        }
    }
}

private struct PopEffect: ViewModifier {
    let delay: Double

    @State private var hasPopped = false
    @Environment(\.accessibilityReduceMotion) private var isMotionReduced

    func body(content: Content) -> some View {
        let isHidden = !hasPopped && !isMotionReduced
        content
            .scaleEffect(isHidden ? 0.2 : 1)
            .opacity(isHidden ? 0 : 1)
            .onAppear { withAnimation(Motion.pop.delay(delay)) { hasPopped = true } }
    }
}
