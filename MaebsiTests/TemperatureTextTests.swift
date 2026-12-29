import Testing
@testable import Maebsi

struct TemperatureTextTests {
    @Test("기온을 글자로 바꾼다", arguments: [(-6, "−6°"), (0, "0°"), (12, "12°")])
    func formats(celsius: Int, expected: String) {
        #expect(celsius.temperatureText == expected)
    }
}
