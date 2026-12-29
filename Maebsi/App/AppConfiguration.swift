import Foundation

/// 빌드 설정(Config/*.xcconfig)에서 온 값. 다른 곳에서는 Info.plist를 직접 읽지 않는다.
enum AppConfiguration {
    static let apiBaseURL: URL = {
        guard
            let text = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String,
            let url = URL(string: text), url.host() != nil
        else {
            preconditionFailure("Config의 API_BASE_URL이 비어 있거나 주소가 아닙니다.")
        }
        return url
    }()
}
