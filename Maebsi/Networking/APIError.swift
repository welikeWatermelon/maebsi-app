/// 서버가 돌려준 오류. code는 서버의 error-codes.ts에 있다.
nonisolated struct APIError: Error, Equatable {
    static let unknownCode = "UNKNOWN"

    let statusCode: Int
    let code: String
}
