import SwiftUI

/// 사진이 없는 날. 옷마다 색 동그라미와 이름을 보여준다.
struct OutfitColorList: View {
    let items: [OutfitItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            ForEach(items, id: \.name) { item in
                HStack(spacing: 18) {
                    Circle()
                        .fill(Color(hex: item.color))
                        .stroke(AppColor.text.opacity(0.08))
                        .frame(width: 52, height: 52)
                    Text(item.name)
                        .textStyle(.colorItem)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

#if DEBUG
    #Preview {
        OutfitColorList(items: Recommendation.sample.outfit.items)
            .padding()
    }
#endif
