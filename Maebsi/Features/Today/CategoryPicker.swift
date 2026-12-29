import SwiftUI

struct CategoryPicker: View {
    @Binding var selection: OutfitCategory

    var body: some View {
        Picker("스타일", selection: $selection) {
            ForEach(OutfitCategory.allCases) { category in
                Text(category.name).tag(category)
            }
        }
        .pickerStyle(.segmented)
    }
}
