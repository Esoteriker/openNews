import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = NewsListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading AI news...")
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 12) {
                        Text("Load failed")
                            .font(.headline)
                        Text(error)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task {
                                await viewModel.loadTodayNews()
                            }
                        }
                    }
                    .padding()
                } else {
                    List(viewModel.items) { item in
                        NavigationLink(value: item) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.title)
                                    .font(.headline)
                                Text(item.source)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Today AI News")
            .navigationDestination(for: NewsItem.self) { item in
                NewsDetailView(item: item)
            }
            .task {
                if viewModel.items.isEmpty {
                    await viewModel.loadTodayNews()
                }
            }
        }
    }
}

private struct NewsDetailView: View {
    @StateObject private var viewModel: NewsDetailViewModel

    init(item: NewsItem) {
        _viewModel = StateObject(wrappedValue: NewsDetailViewModel(item: item))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if viewModel.isLoading {
                    ProgressView("Refreshing...")
                }

                Text(viewModel.item.title)
                    .font(.title3)
                    .bold()

                Text(viewModel.item.source)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                Text(viewModel.item.summary.isEmpty ? "No summary provided." : viewModel.item.summary)
                    .font(.body)

                if let url = URL(string: viewModel.item.link) {
                    Link("Read original article", destination: url)
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.refreshDetail()
        }
    }
}
