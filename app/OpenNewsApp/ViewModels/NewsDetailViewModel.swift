import Foundation

@MainActor
final class NewsDetailViewModel: ObservableObject {
    @Published var item: NewsItem

    init(item: NewsItem) {
        self.item = item
    }
}
