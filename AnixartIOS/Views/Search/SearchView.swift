import SwiftUI
import Combine

// MARK: - ViewModel
class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [Release] = []
    @Published var isLoading = false
    @Published var selectedTab = SearchTab.releases

    private var cancellables = Set<AnyCancellable>()
    private let api = APIService.shared

    enum SearchTab: String, CaseIterable {
        case releases = "Аниме"
        case profiles = "Профили"
        case collections = "Коллекции"
        case articles = "Статьи"
    }

    init() {
        $query
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .filter { !$0.isEmpty }
            .sink { [weak self] q in
                self?.search(query: q)
            }
            .store(in: &cancellables)
    }

    func search(query: String) {
        isLoading = true
        api.searchReleases(query: query, page: 1)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                self?.results = response.content ?? []
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
}

// MARK: - Search View
struct SearchView: View {
    @StateObject private var vm = SearchViewModel()
    @State private var selectedRelease: Release? = nil
    @FocusState private var searchFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                AnixartTheme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search Bar
                    HStack(spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(vm.query.isEmpty ? AnixartTheme.textMuted : AnixartTheme.accent)

                            TextField("Поиск аниме, профилей...", text: $vm.query)
                                .foregroundColor(AnixartTheme.textPrimary)
                                .font(AnixartFont.body())
                                .focused($searchFocused)
                                .autocorrectionDisabled()

                            if !vm.query.isEmpty {
                                Button(action: { vm.query = "" }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(AnixartTheme.textMuted)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(AnixartTheme.surface)
                        .cornerRadius(14)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                    // Tab selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(SearchViewModel.SearchTab.allCases, id: \.self) { tab in
                                SearchTabButton(title: tab.rawValue, isSelected: vm.selectedTab == tab) {
                                    withAnimation(.spring(response: 0.3)) {
                                        vm.selectedTab = tab
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 12)

                    Divider().background(AnixartTheme.surfaceElevated)

                    // Results
                    if vm.query.isEmpty {
                        SearchEmptyState()
                    } else if vm.isLoading {
                        Spacer()
                        ProgressView().tint(AnixartTheme.accent)
                        Spacer()
                    } else if vm.results.isEmpty {
                        SearchNoResults(query: vm.query)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(vm.results) { release in
                                    Button(action: { selectedRelease = release }) {
                                        ReleaseListRow(release: release)
                                    }
                                    .buttonStyle(.plain)

                                    Divider()
                                        .background(AnixartTheme.surfaceElevated)
                                        .padding(.leading, 76)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Поиск")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
        .sheet(item: $selectedRelease) { release in
            ReleaseDetailView(release: release)
        }
    }
}

// MARK: - Release List Row
struct ReleaseListRow: View {
    let release: Release

    var body: some View {
        HStack(spacing: 14) {
            // Thumbnail
            AsyncImage(url: URL(string: release.image ?? "")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle().fill(AnixartTheme.surface).shimmer()
            }
            .frame(width: 56, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 5) {
                Text(release.title ?? release.titleOrig ?? "—")
                    .font(AnixartFont.body())
                    .fontWeight(.semibold)
                    .foregroundColor(AnixartTheme.textPrimary)
                    .lineLimit(2)

                if let orig = release.titleOrig, release.title != nil {
                    Text(orig)
                        .font(AnixartFont.caption(12))
                        .foregroundColor(AnixartTheme.textSecondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    if let year = release.year {
                        Text(year)
                            .font(AnixartFont.caption(12))
                            .foregroundColor(AnixartTheme.textMuted)
                    }
                    if let type = release.type?.value {
                        TagBadge(text: type, color: AnixartTheme.accent)
                    }
                    if let status = release.status?.value {
                        TagBadge(text: status, color: AnixartTheme.watching)
                    }
                }

                if let rating = release.rating {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(AnixartTheme.ratingGold)
                        Text(String(format: "%.1f", rating))
                            .font(AnixartFont.caption(12))
                            .foregroundColor(AnixartTheme.textSecondary)
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(AnixartTheme.textMuted)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Tag Badge
struct TagBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(AnixartFont.caption(10))
            .foregroundColor(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .cornerRadius(4)
    }
}

struct SearchTabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AnixartFont.body(14))
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : AnixartTheme.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? AnixartTheme.accentGradient : LinearGradient(colors: [AnixartTheme.surface], startPoint: .top, endPoint: .bottom))
                .cornerRadius(20)
        }
    }
}

struct SearchEmptyState: View {
    let suggestions = ["Атака Титанов", "Наруто", "Jujutsu Kaisen", "One Piece", "Demon Slayer"]

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(AnixartTheme.textMuted)
            Text("Найдите любимое аниме")
                .font(AnixartFont.headline())
                .foregroundColor(AnixartTheme.textSecondary)

            VStack(alignment: .leading, spacing: 8) {
                Text("Популярные запросы")
                    .font(AnixartFont.caption())
                    .foregroundColor(AnixartTheme.textMuted)
                    .padding(.horizontal, 20)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(suggestions, id: \.self) { s in
                            Text(s)
                                .font(AnixartFont.body(14))
                                .foregroundColor(AnixartTheme.accent)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(AnixartTheme.accent.opacity(0.1))
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(AnixartTheme.accent.opacity(0.3), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            Spacer()
        }
    }
}

struct SearchNoResults: View {
    let query: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "questionmark.circle")
                .font(.system(size: 48))
                .foregroundColor(AnixartTheme.textMuted)
            Text("По запросу «\(query)» ничего не найдено")
                .font(AnixartFont.body())
                .foregroundColor(AnixartTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }
}
