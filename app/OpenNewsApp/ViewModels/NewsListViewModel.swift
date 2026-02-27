import Foundation

@MainActor
final class NewsListViewModel: ObservableObject {
    @Published var items: [NewsItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiClient: APIClient

    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }

    func loadTodayNews() async {
        isLoading = true
        errorMessage = nil

        do {
            items = try await apiClient.fetchTodayNews()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
