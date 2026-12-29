@testable import Maebsi
import Testing

struct TemperatureTextTests {
    @Test(arguments: [(-6, "−6°"), (0, "0°"), (12, "12°")])
    func `기온을 글자로 바꾼다`(celsius: Int, expected: String) {
        #expect(celsius.temperatureText == expected)
    }
}
