import SwiftUI

struct OutfitPhoto: View {
    let url: URL
    let isDropping: Bool

    var body: some View {
        AsyncImage(url: url) { phase in
            if let photo = phase.image {
                photo
                    .resizable()
                    .scaledToFit()
                    .modifier(DropEffect(isActive: isDropping))
            } else {
                Color.clear
            }
        }
        // 스타일을 바꾸면 새 사진이 처음부터 다시 나타나게 한다.
        .id(url)
    }
}
