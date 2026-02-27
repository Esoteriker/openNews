import Foundation

struct NewsItem: Identifiable, Decodable, Hashable {
    let id: String
    let title: String
    let link: String
    let summary: String
    let source: String
    let publishedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case link
        case summary
        case source
        case publishedAt = "published_at"
    }
}

struct NewsListResponse: Decodable {
    let date: String
    let count: Int
    let items: [NewsItem]
}
