import Foundation

enum NewsAPIError: LocalizedError {
    case invalidBaseURL
    case badStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidBaseURL:
            return "Invalid API base URL"
        case .badStatus(let code):
            return "API request failed with status code \(code)"
        }
    }
}

struct NewsAPIClient {
    private let baseURL: URL

    init(baseURLString: String = AppConfig.baseURL) throws {
        guard let baseURL = URL(string: baseURLString) else {
            throw NewsAPIError.invalidBaseURL
        }
        self.baseURL = baseURL
    }

    func fetchTodayFeed(limit: Int = AppConfig.todayFeedLimit) async throws -> [NewsItem] {
        var components = URLComponents(
            url: baseURL.appendingPathComponent("feed/today"),
            resolvingAgainstBaseURL: false
        )
        components?.queryItems = [URLQueryItem(name: "limit", value: String(limit))]

        guard let url = components?.url else {
            throw NewsAPIError.invalidBaseURL
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw NewsAPIError.badStatus(-1)
        }
        guard (200...299).contains(http.statusCode) else {
            throw NewsAPIError.badStatus(http.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)

            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: raw) {
                return date
            }

            let fallback = ISO8601DateFormatter()
            fallback.formatOptions = [.withInternetDateTime]
            if let date = fallback.date(from: raw) {
                return date
            }

            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid ISO8601 date string: \(raw)"
            )
        }

        let payload = try decoder.decode(TodayFeedResponse.self, from: data)
        return payload.items
    }
}
