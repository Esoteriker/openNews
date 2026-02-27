import Foundation

@MainActor
final class NewsDetailViewModel: ObservableObject {
    @Published var item: NewsItem
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiClient: APIClient

    init(item: NewsItem, apiClient: APIClient = APIClient()) {
        self.item = item
        self.apiClient = apiClient
    }

    func refreshDetail() async {
        isLoading = true
        errorMessage = nil

        do {
            item = try await apiClient.fetchNewsDetail(id: item.id)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
