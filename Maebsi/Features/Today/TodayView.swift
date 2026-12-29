import SwiftUI

/// 화면 모양은 디자인 확정 전이라 최소한으로만 둔다. 데이터 흐름과 상태 처리가 먼저다.
struct TodayView: View {
    @State var viewModel: TodayViewModel

    var body: some View {
        VStack {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            CategoryPicker(selection: $viewModel.category)
                .padding()
        }
        .task(id: viewModel.category) { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView()
        case let .loaded(recommendation):
            OutfitView(recommendation: recommendation)
        case .preparing:
            ContentUnavailableView(
                "오늘 옷차림을 준비하고 있어요",
                systemImage: "clock",
                description: Text("준비되면 이 자리에 보여드려요"),
            )
        case .failed:
            ContentUnavailableView {
                Label("옷차림을 불러오지 못했어요", systemImage: "wifi.exclamationmark")
            } description: {
                Text("인터넷 연결을 확인해 주세요")
            } actions: {
                Button("다시 시도") { Task { await viewModel.load() } }
            }
        }
    }
}

#if DEBUG
    private struct PreviewService: RecommendationService {
        func fetchToday(category _: OutfitCategory) async throws -> Recommendation {
            .sample
        }
    }

    #Preview {
        TodayView(viewModel: TodayViewModel(service: PreviewService()))
    }
#endif
