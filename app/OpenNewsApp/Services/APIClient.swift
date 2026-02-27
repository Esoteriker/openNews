import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case badStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API base URL"
        case .badStatus(let code):
            return "API request failed with status code \(code)"
        }
    }
}

struct APIClient {
    private let baseURL: String

    init(baseURL: String = ProcessInfo.processInfo.environment["API_BASE_URL"] ?? "http://127.0.0.1:8000") {
        self.baseURL = baseURL
    }

    func fetchTodayNews() async throws -> [NewsItem] {
        guard let url = URL(string: "\(baseURL)/api/v1/news/today") else {
            throw APIError.invalidURL
        }
        let payload: NewsListResponse = try await get(url: url, as: NewsListResponse.self)
        return payload.items
    }

    func fetchNewsDetail(id: String) async throws -> NewsItem {
        guard let url = URL(string: "\(baseURL)/api/v1/news/\(id)") else {
            throw APIError.invalidURL
        }
        return try await get(url: url, as: NewsItem.self)
    }

    private func get<T: Decodable>(url: URL, as type: T.Type) async throws -> T {
        var request = URLRequest(url: url)
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw APIError.badStatus(-1)
        }

        guard (200...299).contains(http.statusCode) else {
            throw APIError.badStatus(http.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)
            guard let date = ISO8601DateFormatter().date(from: raw) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Invalid ISO8601 date string: \(raw)"
                )
            }
            return date
        }

        return try decoder.decode(type, from: data)
    }
}
