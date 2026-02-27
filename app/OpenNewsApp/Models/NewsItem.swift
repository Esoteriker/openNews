import Foundation

struct NewsItem: Identifiable, Decodable, Hashable {
    let id: String
    let title: String
    let url: String
    let source: String
    let publishedAt: Date
    let summary: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case url
        case source
        case publishedAt = "published_at"
        case summary
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        url = try container.decode(String.self, forKey: .url)
        source = try container.decode(String.self, forKey: .source)
        publishedAt = try container.decode(Date.self, forKey: .publishedAt)
        summary = try container.decodeIfPresent(String.self, forKey: .summary)
        id = try container.decodeIfPresent(String.self, forKey: .id) ?? url
    }
}

struct TodayFeedResponse: Decodable {
    let count: Int
    let items: [NewsItem]
}
