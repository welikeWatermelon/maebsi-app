nonisolated enum OutfitCategory: String, Decodable, CaseIterable, Identifiable {
    case minimal = "MINIMAL"
    case casual = "CASUAL"

    var id: Self {
        self
    }

    var name: String {
        switch self {
        case .minimal: "미니멀"
        case .casual: "캐주얼"
        }
    }
}
