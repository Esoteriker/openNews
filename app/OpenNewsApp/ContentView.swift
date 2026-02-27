import SafariServices
import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var viewModel = NewsListViewModel()

    var body: some View {
        NavigationSplitView {
            ZStack {
                TechBackground()

                VStack(spacing: 12) {
                    ControlPanel(viewModel: viewModel)

                    if viewModel.filteredItems.isEmpty && !viewModel.isLoading {
                        ContentUnavailableView(
                            "No matching signals",
                            systemImage: "dot.radiowaves.left.and.right",
                            description: Text("Try adjusting filters or refresh.")
                        )
                        .frame(maxHeight: .infinity)
                    } else {
                        List(selection: $viewModel.selectedItem) {
                            ForEach(viewModel.filteredItems) { item in
                                NewsRowCard(
                                    item: item,
                                    isSelected: viewModel.selectedItem?.id == item.id,
                                    isFavorite: viewModel.isFavorite(item),
                                    onFavoriteTap: { viewModel.toggleFavorite(item) }
                                )
                                .tag(item)
                                .listRowInsets(EdgeInsets(top: 7, leading: 8, bottom: 7, trailing: 8))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                            }
                        }
                        .scrollContentBackground(.hidden)
                        .listStyle(.plain)
                        .refreshable {
                            await viewModel.refresh()
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 6)
            }
            .navigationTitle("OpenNews")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.refresh() }
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        } detail: {
            ZStack {
                TechBackground()

                if let item = viewModel.selectedItem {
                    NewsDetailView(
                        item: item,
                        isFavorite: viewModel.isFavorite(item),
                        onToggleFavorite: { viewModel.toggleFavorite(item) }
                    )
                } else {
                    ContentUnavailableView(
                        "No article selected",
                        systemImage: "newspaper",
                        description: Text("Select a signal from the left panel.")
                    )
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .task {
            await viewModel.loadInitial()
        }
        .onChange(of: viewModel.searchText) { _, _ in
            viewModel.refreshSelectionForCurrentFilters()
        }
        .onChange(of: viewModel.selectedSource) { _, _ in
            viewModel.refreshSelectionForCurrentFilters()
        }
        .onChange(of: viewModel.sortOrder) { _, _ in
            viewModel.refreshSelectionForCurrentFilters()
        }
        .onChange(of: viewModel.showFavoritesOnly) { _, _ in
            viewModel.refreshSelectionForCurrentFilters()
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.filteredItems)
    }
}

private struct ControlPanel: View {
    @ObservedObject var viewModel: NewsListViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Text("SIGNAL CONSOLE")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(.secondary)

                Circle()
                    .fill(viewModel.isLoading ? Color.orange : Color.green)
                    .frame(width: 8, height: 8)

                Text("\(viewModel.filteredItems.count)/\(viewModel.items.count)")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)

                Spacer()

                if let lastUpdated = viewModel.lastUpdated {
                    Text(lastUpdated.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search title/source/summary", text: $viewModel.searchText)
                    .textInputAutocapitalization(.never)
                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(.ultraThinMaterial))

            HStack(spacing: 10) {
                Picker("Source", selection: $viewModel.selectedSource) {
                    ForEach(viewModel.sourceOptions, id: \.self) { source in
                        Text(source).tag(source)
                    }
                }
                .pickerStyle(.menu)

                Toggle(isOn: $viewModel.showFavoritesOnly) {
                    Label("Favorites", systemImage: "star.fill")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .toggleStyle(.switch)
            }

            Picker("Sort", selection: $viewModel.sortOrder) {
                ForEach(FeedSortOrder.allCases) { order in
                    Text(order.title).tag(order)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
    }
}

private struct NewsRowCard: View {
    let item: NewsItem
    let isSelected: Bool
    let isFavorite: Bool
    let onFavoriteTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(item.source.uppercased())
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)

                    Text(item.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .lineLimit(2)
                        .foregroundStyle(.primary)
                }

                Spacer(minLength: 0)

                Button(action: onFavoriteTap) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .foregroundStyle(isFavorite ? .yellow : .secondary)
                }
                .buttonStyle(.plain)
            }

            if let summary = item.summary, !summary.isEmpty {
                Text(summary)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .lineLimit(2)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                TinyBadge(text: item.publishedAt.formatted(date: .abbreviated, time: .shortened))
                TinyBadge(text: URL(string: item.url)?.host ?? "Source")
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.18))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(isSelected ? Color.cyan.opacity(0.85) : Color.white.opacity(0.14), lineWidth: 1)
                )
        )
        .shadow(color: isSelected ? Color.cyan.opacity(0.18) : Color.black.opacity(0.10), radius: 10, y: 4)
    }
}

private struct TinyBadge: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .medium, design: .monospaced))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        Capsule(style: .continuous)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )
            )
    }
}

private struct NewsDetailView: View {
    let item: NewsItem
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    @State private var isShowingBrowser = false
    @State private var isShowingShareSheet = false
    @State private var showCopyToast = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        TinyBadge(text: item.source)
                        TinyBadge(text: item.publishedAt.formatted(date: .complete, time: .shortened))
                    }

                    Text(item.title)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(item.url)
                        .font(.system(size: 12, weight: .regular, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .textSelection(.enabled)
                }
                .padding(18)
                .background(glassCard)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Summary")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.secondary)

                    Text(summaryText)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .textSelection(.enabled)
                }
                .padding(18)
                .background(glassCard)

                HStack(spacing: 10) {
                    ActionButton(title: "Open", systemName: "arrow.up.right.square", fill: .cyan) {
                        isShowingBrowser = true
                    }

                    ActionButton(title: "Share", systemName: "square.and.arrow.up", fill: .indigo) {
                        isShowingShareSheet = true
                    }

                    ActionButton(title: "Copy Link", systemName: "link", fill: .gray) {
                        UIPasteboard.general.string = item.url
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showCopyToast = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showCopyToast = false
                            }
                        }
                    }

                    ActionButton(
                        title: isFavorite ? "Saved" : "Save",
                        systemName: isFavorite ? "star.fill" : "star",
                        fill: .yellow
                    ) {
                        onToggleFavorite()
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: 960)
            .overlay(alignment: .topTrailing) {
                if showCopyToast {
                    Text("Link copied")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(.ultraThinMaterial, in: Capsule())
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
        .navigationTitle("Briefing")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isShowingBrowser) {
            if let url = URL(string: item.url) {
                InAppBrowser(url: url)
                    .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $isShowingShareSheet) {
            ShareSheet(activityItems: [item.url])
        }
    }

    private var glassCard: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
    }

    private var summaryText: String {
        guard let summary = item.summary, !summary.isEmpty else {
            return "No summary provided. Open the original source for full context."
        }
        return summary
    }
}

private struct ActionButton: View {
    let title: String
    let systemName: String
    let fill: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: systemName)
                Text(title)
                    .fontWeight(.semibold)
            }
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .foregroundStyle(.white)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(fill.opacity(0.85))
            )
        }
        .buttonStyle(.plain)
    }
}

private struct TechBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let base = colorScheme == .dark
            ? LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.08, blue: 0.11),
                    Color(red: 0.09, green: 0.12, blue: 0.17),
                    Color(red: 0.07, green: 0.10, blue: 0.14)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            : LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.95, blue: 0.98),
                    Color(red: 0.88, green: 0.91, blue: 0.95),
                    Color(red: 0.91, green: 0.93, blue: 0.97)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

        base
            .overlay {
                GridOverlay()
                    .opacity(colorScheme == .dark ? 0.20 : 0.10)
            }
            .overlay {
                RadialGlowOverlay()
                    .opacity(colorScheme == .dark ? 0.35 : 0.18)
            }
            .ignoresSafeArea()
    }
}

private struct GridOverlay: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let step: CGFloat = 34

            stride(from: CGFloat(0), through: size.width, by: step).forEach { x in
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }

            stride(from: CGFloat(0), through: size.height, by: step).forEach { y in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }

            context.stroke(path, with: .color(.white.opacity(0.25)), lineWidth: 0.35)
        }
    }
}

private struct RadialGlowOverlay: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.cyan.opacity(0.35))
                .frame(width: 260)
                .blur(radius: 70)
                .offset(x: -120, y: -220)

            Circle()
                .fill(Color.blue.opacity(0.25))
                .frame(width: 340)
                .blur(radius: 90)
                .offset(x: 190, y: -70)
        }
    }
}

private struct InAppBrowser: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
        // No-op
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No-op
    }
}
