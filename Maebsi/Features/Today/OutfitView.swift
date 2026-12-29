import SwiftUI

struct OutfitView: View {
    let recommendation: Recommendation

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if let image = recommendation.image {
                    OutfitPhoto(image: image)
                }
                Text(recommendation.outfit.summary)
                    .font(.title3.bold())
                Text(recommendation.outfit.items.map(\.name).joined(separator: ", "))
                temperatures
                source
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
    }

    private var temperatures: some View {
        HStack(spacing: 22) {
            ForEach(recommendation.weather.periods, id: \.period) { weather in
                Text("\(weather.period.name) \(weather.temperature.temperatureText)")
            }
        }
    }

    private var source: some View {
        Text("날씨 \(recommendation.weather.source)\(recommendation.image == nil ? "" : ", 옷 사진 AI 생성")")
            .font(.caption2)
            .foregroundStyle(.secondary)
    }
}

private struct OutfitPhoto: View {
    let image: OutfitImage

    var body: some View {
        AsyncImage(url: image.url) { photo in
            photo.resizable().scaledToFit()
        } placeholder: {
            Color.clear
        }
        .aspectRatio(3 / 4, contentMode: .fit)
        .accessibilityLabel(image.alt)
    }
}

#if DEBUG
    #Preview {
        OutfitView(recommendation: .sample)
    }
#endif
