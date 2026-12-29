import SwiftUI

struct CategoryPicker: View {
    @Binding var selection: OutfitCategory

    var body: some View {
        HStack(spacing: 0) {
            ForEach(OutfitCategory.allCases) { category in
                let isSelected = category == selection
                Button { selection = category } label: {
                    Text(category.name)
                        .textStyle(.section)
                        .foregroundStyle(isSelected ? AppColor.text : AppColor.disabledText)
                        .padding(.horizontal, 10)
                        .frame(minHeight: Layout.buttonSize)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}
