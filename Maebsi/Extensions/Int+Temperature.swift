extension Int {
    /// 기온 글자. 화면에서는 붙임표(-) 대신 진짜 빼기 기호를 쓴다. 예: −6°
    nonisolated var temperatureText: String {
        "\(self < 0 ? "−" : "")\(magnitude)°"
    }
}
