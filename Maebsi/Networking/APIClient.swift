import Foundation

struct APIClient {
    let baseURL: URL
    var session: URLSession = .shared

    func get<Response: Decodable>(_ path: String, query: [String: String] = [:]) async throws -> Response {
        let (data, response) = try await session.data(from: makeURL(path: path, query: query))
        guard let response = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        return try Self.decode(data, statusCode: response.statusCode)
    }

    func makeURL(path: String, query: [String: String]) -> URL {
        let items = query.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
        return baseURL.appending(path: path).appending(queryItems: items)
    }

    static func decode<Response: Decodable>(_ data: Data, statusCode: Int) throws -> Response {
        guard (200 ..< 300).contains(statusCode) else {
            // 서버 앞의 프록시가 HTML로 답할 수도 있어서 JSON이 아니어도 견딘다.
            let problem = try? JSONDecoder().decode(Problem.self, from: data)
            throw APIError(statusCode: statusCode, code: problem?.code ?? APIError.unknownCode)
        }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}

private nonisolated struct Problem: Decodable {
    let code: String
}
