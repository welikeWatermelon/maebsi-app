import Foundation
@testable import Maebsi
import Testing

struct APIClientTests {
    @Test
    func `주소에 경로와 조건을 붙인다`() throws {
        let client = try APIClient(baseURL: #require(URL(string: "http://test.local:3000")))
        let url = client.makeURL(path: "v1/recommendations/today", query: ["category": "CASUAL"])
        #expect(url.absoluteString == "http://test.local:3000/v1/recommendations/today?category=CASUAL")
    }

    @Test
    func `서버 응답에 모르는 값이 더 있어도 읽는다`() throws {
        let json = """
        {
          "date": "2027-01-15", "category": "MINIMAL", "version": 2,
          "weather": {
            "region": "서울", "issuedAt": "2027-01-15T05:00:00+09:00", "source": "기상청",
            "periods": [{ "period": "MORNING", "temperature": -6, "sky": "CLEAR",
                          "precipitation": "NONE", "precipitationProbability": 0 }]
          },
          "outfit": { "summary": "오늘은 추워요.", "items": [{ "slot": "OUTER", "name": "차콜 울 코트", "color": "#3A3D42" }] },
          "image": { "url": "http://test.local/a.jpg", "thumbnailUrl": "http://test.local/a-small.jpg",
                     "alt": "차콜 울 코트 차림", "aiGenerated": true }
        }
        """
        let recommendation: Recommendation = try APIClient.decode(Data(json.utf8), statusCode: 200)
        let morning = PeriodWeather(period: .morning, temperature: -6, precipitation: .none)
        #expect(recommendation.date == CalendarDate(year: 2027, month: 1, day: 15))
        #expect(recommendation.weather.periods == [morning])
        #expect(recommendation.outfit.items == [OutfitItem(name: "차콜 울 코트", color: "#3A3D42")])
        #expect(recommendation.image?.url == URL(string: "http://test.local/a.jpg"))
    }

    @Test
    func `사진이 없는 날은 image가 nil이다`() throws {
        let json = """
        { "date": "2027-01-15", "category": "CASUAL", "weather": { "periods": [], "source": "기상청" },
          "outfit": { "summary": "", "items": [] }, "image": null }
        """
        let recommendation: Recommendation = try APIClient.decode(Data(json.utf8), statusCode: 200)
        #expect(recommendation.image == nil)
    }

    @Test
    func `한 달 기록을 읽는다`() throws {
        let json = """
        { "month": "2027-01", "category": "CASUAL", "days": [
          { "date": "2027-01-15", "temperature": 2, "sky": "OVERCAST", "precipitation": "SNOW",
            "thumbnailUrl": null, "colors": ["#28324A"] }
        ] }
        """
        let records: MonthRecords = try APIClient.decode(Data(json.utf8), statusCode: 200)
        let expected = DayRecord(
            date: CalendarDate(year: 2027, month: 1, day: 15),
            temperature: 2,
            sky: .overcast,
            precipitation: .snow,
            thumbnailURL: nil,
            colors: ["#28324A"],
        )
        #expect(records.days == [expected])
    }

    @Test
    func `날짜가 아닌 글자는 읽지 않는다`() {
        #expect(throws: DecodingError.self) {
            let _: [CalendarDate] = try APIClient.decode(Data(#"["어제"]"#.utf8), statusCode: 200)
        }
    }

    @Test(arguments: [
        (404, #"{"code":"RECOMMENDATION_NOT_READY"}"#, "RECOMMENDATION_NOT_READY"),
        (502, "<html></html>", APIError.unknownCode),
    ])
    func `오류는 상태와 코드를 담아 던진다`(statusCode: Int, body: String, code: String) {
        #expect(throws: APIError(statusCode: statusCode, code: code)) {
            let _: Recommendation = try APIClient.decode(Data(body.utf8), statusCode: statusCode)
        }
    }
}
