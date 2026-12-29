import Foundation
import Testing
@testable import Maebsi

struct APIClientTests {
    @Test("주소에 경로와 조건을 붙인다")
    func makesURL() throws {
        let client = try APIClient(baseURL: #require(URL(string: "http://test.local:3000")))
        let url = client.makeURL(path: "v1/recommendations/today", query: ["category": "CASUAL"])
        #expect(url.absoluteString == "http://test.local:3000/v1/recommendations/today?category=CASUAL")
    }

    @Test("서버 응답을 읽는다. 모르는 값이 더 있어도 된다")
    func decodesRecommendation() throws {
        let json = """
        {
          "date": "2027-01-15", "category": "MINIMAL", "version": 2,
          "weather": {
            "region": "서울", "issuedAt": "2027-01-15T05:00:00+09:00", "source": "기상청",
            "periods": [{ "period": "MORNING", "temperature": -6, "sky": "CLEAR",
                          "precipitation": "NONE", "precipitationProbability": 0 }]
          },
          "outfit": { "summary": "오늘은 추워요.", "items": [{ "slot": "OUTER", "name": "차콜 울 코트" }] },
          "image": { "url": "http://test.local/a.jpg", "thumbnailUrl": "http://test.local/a-small.jpg",
                     "alt": "차콜 울 코트 차림", "aiGenerated": true }
        }
        """
        let recommendation: Recommendation = try APIClient.decode(Data(json.utf8), statusCode: 200)
        #expect(recommendation.category == .minimal)
        #expect(recommendation.weather.periods == [PeriodWeather(period: .morning, temperature: -6)])
        #expect(recommendation.outfit.items == [OutfitItem(name: "차콜 울 코트")])
        #expect(recommendation.image?.alt == "차콜 울 코트 차림")
    }

    @Test("사진이 없는 날은 image가 nil이다")
    func decodesMissingImage() throws {
        let json = """
        { "date": "2027-01-15", "category": "CASUAL", "weather": { "periods": [], "source": "기상청" },
          "outfit": { "summary": "", "items": [] }, "image": null }
        """
        let recommendation: Recommendation = try APIClient.decode(Data(json.utf8), statusCode: 200)
        #expect(recommendation.image == nil)
    }

    @Test("오류는 상태와 코드를 담아 던진다", arguments: [
        (404, #"{"code":"RECOMMENDATION_NOT_READY"}"#, "RECOMMENDATION_NOT_READY"),
        (502, "<html></html>", APIError.unknownCode),
    ])
    func throwsAPIError(statusCode: Int, body: String, code: String) {
        #expect(throws: APIError(statusCode: statusCode, code: code)) {
            let _: Recommendation = try APIClient.decode(Data(body.utf8), statusCode: statusCode)
        }
    }
}
