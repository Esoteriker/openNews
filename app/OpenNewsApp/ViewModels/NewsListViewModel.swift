import Foundation

enum FeedSortOrder: String, CaseIterable, Identifiable {
    case newest
    case oldest

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest:
            return "Newest"
        case .oldest:
            return "Oldest"
        }
    }
}

@MainActor
final class NewsListViewModel: ObservableObject {
    @Published var items: [NewsItem] = []
    @Published var selectedItem: NewsItem?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedSource = "All"
    @Published var sortOrder: FeedSortOrder = .newest
    @Published var showFavoritesOnly = false
    @Published private(set) var favorites: Set<String> = []
    @Published private(set) var lastUpdated: Date?

    private let apiClient: NewsAPIClient?

    init(apiClient: NewsAPIClient? = nil) {
        self.apiClient = apiClient ?? (try? NewsAPIClient())
    }

    var sourceOptions: [String] {
        let sources = Set(items.map(\.source))
        return ["All"] + sources.sorted()
    }

    var filteredItems: [NewsItem] {
        var result = items

        if selectedSource != "All" {
            result = result.filter { $0.source == selectedSource }
        }

        let keyword = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !keyword.isEmpty {
            result = result.filter { item in
                item.title.localizedCaseInsensitiveContains(keyword) ||
                item.source.localizedCaseInsensitiveContains(keyword) ||
                (item.summary?.localizedCaseInsensitiveContains(keyword) ?? false)
            }
        }

        if showFavoritesOnly {
            result = result.filter { favorites.contains($0.id) }
        }

        result.sort { lhs, rhs in
            switch sortOrder {
            case .newest:
                return lhs.publishedAt > rhs.publishedAt
            case .oldest:
                return lhs.publishedAt < rhs.publishedAt
            }
        }
        return result
    }

    func loadInitial() async {
        guard items.isEmpty else { return }
        await load()
    }

    func refresh() async {
        await load()
    }

    func refreshSelectionForCurrentFilters() {
        let visible = filteredItems
        if visible.isEmpty {
            selectedItem = nil
            return
        }
        guard let current = selectedItem else {
            selectedItem = visible.first
            return
        }
        if let matched = visible.first(where: { $0.id == current.id }) {
            selectedItem = matched
        } else {
            selectedItem = visible.first
        }
    }

    func toggleFavorite(_ item: NewsItem) {
        if favorites.contains(item.id) {
            favorites.remove(item.id)
        } else {
            favorites.insert(item.id)
        }
        refreshSelectionForCurrentFilters()
    }

    func isFavorite(_ item: NewsItem) -> Bool {
        favorites.contains(item.id)
    }

    private func load() async {
        isLoading = true
        errorMessage = nil

        guard let apiClient else {
            errorMessage = "Invalid baseURL in Config.swift"
            isLoading = false
            return
        }

        do {
            let fetched = try await apiClient.fetchTodayFeed(limit: AppConfig.todayFeedLimit)
            items = fetched
            lastUpdated = Date()
            refreshSelectionForCurrentFilters()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
