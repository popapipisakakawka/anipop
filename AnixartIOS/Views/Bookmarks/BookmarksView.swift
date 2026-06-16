import SwiftUI
import Combine

class BookmarksViewModel: ObservableObject {
    @Published var selectedStatus: BookmarkStatus = .watching
    @Published var releases: [Release] = []
    @Published var isLoading = false
    @Published var page = 1
    @Published var hasMore = true

    private var cancellables = Set<AnyCancellable>()
    private let api = APIService.shared

    init() { load() }

    func selectStatus(_ status: BookmarkStatus) {
        selectedStatus = status
        releases = []
        page = 1
        hasMore = true
        load()
    }

    func load() {
        guard !isLoading, hasMore else { return }
        isLoading = true
        api.getBookmarks(status: selectedStatus.rawValue, page: page)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                let items = response.content ?? []
                self?.releases.append(contentsOf: items)
                self?.hasMore = items.count >= 20
                self?.page += 1
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
}

struct BookmarksView: View {
    @StateObject private var vm = BookmarksViewModel()
    @State private var selectedRelease: Release? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                AnixartTheme.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Status tabs
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(BookmarkStatus.allCases, id: \.rawValue) { status in
                                BookmarkStatusTab(
                                    status: status,
                                    isSelected: vm.selectedStatus == status
                                ) {
                                    vm.selectStatus(status)
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }

                    Divider().background(AnixartTheme.surfaceElevated)

                    if vm.releases.isEmpty && !vm.isLoading {
                        BookmarksEmptyState(status: vm.selectedStatus)
                    } else {
                        ScrollView {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible()),
                                    GridItem(.flexible()),
                                    GridItem(.flexible())
                                ],
                                spacing: 14
                            ) {
                                ForEach(vm.releases) { release in
                                    Button(action: { selectedRelease = release }) {
                                        BookmarkReleaseCard(release: release)
                                    }
                                    .buttonStyle(.plain)
                                    .onAppear {
                                        if release.id == vm.releases.last?.id {
                                            vm.load()
                                        }
                                    }
                                }
                            }
                            .padding(16)

                            if vm.isLoading {
                                ProgressView().tint(AnixartTheme.accent).padding()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Закладки")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
        .sheet(item: $selectedRelease) { release in
            ReleaseDetailView(release: release)
        }
    }
}

struct BookmarkStatusTab: View {
    let status: BookmarkStatus
    let isSelected: Bool
    let action: () -> Void

    var statusColor: Color {
        switch status {
        case .watching: return AnixartTheme.watching
        case .completed: return AnixartTheme.completed
        case .planned: return AnixartTheme.planned
        case .dropped: return AnixartTheme.dropped
        case .hold: return AnixartTheme.onHold
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: status.icon)
                    .font(.system(size: 12))
                Text(status.title)
                    .font(AnixartFont.body(13))
            }
            .foregroundColor(isSelected ? .white : AnixartTheme.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                isSelected
                    ? AnyShapeStyle(statusColor)
                    : AnyShapeStyle(AnixartTheme.surface)
            )
            .cornerRadius(20)
        }
    }
}

struct BookmarkReleaseCard: View {
    let release: Release

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            AsyncImage(url: URL(string: release.image ?? "")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle().fill(AnixartTheme.surface).shimmer()
            }
            .aspectRatio(2/3, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            Text(release.title ?? "—")
                .font(AnixartFont.caption(12))
                .fontWeight(.medium)
                .foregroundColor(AnixartTheme.textPrimary)
                .lineLimit(2)
        }
    }
}

struct BookmarksEmptyState: View {
    let status: BookmarkStatus

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: status.icon)
                .font(.system(size: 52))
                .foregroundColor(AnixartTheme.textMuted)
            Text("Список пуст")
                .font(AnixartFont.headline())
                .foregroundColor(AnixartTheme.textSecondary)
            Text("Добавьте аниме в список «\(status.title)»")
                .font(AnixartFont.body())
                .foregroundColor(AnixartTheme.textMuted)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
}
