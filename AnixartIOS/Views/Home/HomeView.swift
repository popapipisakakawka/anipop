import SwiftUI
import Combine

// MARK: - ViewModel
class HomeViewModel: ObservableObject {
    @Published var sections: [DiscoverSection] = []
    @Published var isLoading = true
    @Published var error: String? = nil

    private var cancellables = Set<AnyCancellable>()
    private let api = APIService.shared

    init() { load() }

    func load() {
        isLoading = true
        api.getDiscover()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let e) = completion {
                    self?.error = e.localizedDescription
                    // Load mock data on error (for demo)
                    self?.loadMockData()
                }
            } receiveValue: { [weak self] response in
                self?.sections = response.content ?? []
                self?.isLoading = false
                if self?.sections.isEmpty == true {
                    self?.loadMockData()
                }
            }
            .store(in: &cancellables)
    }

    private func loadMockData() {
        sections = DiscoverSection.mockSections
    }
}

// MARK: - Home View
struct HomeView: View {
    @StateObject private var vm = HomeViewModel()
    @State private var showNotifications = false
    @State private var selectedRelease: Release? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                AnixartTheme.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 28, pinnedViews: []) {
                        if vm.isLoading {
                            HomeSkeletonView()
                        } else {
                            ForEach(vm.sections) { section in
                                HomeSectionView(section: section) { release in
                                    selectedRelease = release
                                }
                            }
                        }
                    }
                    .padding(.bottom, 24)
                }
                .refreshable { vm.load() }
            }
            .navigationTitle("Anixart")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showNotifications = true }) {
                        Image(systemName: "bell.fill")
                            .foregroundColor(AnixartTheme.textSecondary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: ScheduleView()) {
                        Image(systemName: "calendar")
                            .foregroundColor(AnixartTheme.textSecondary)
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showNotifications) {
            NotificationsView()
        }
        .sheet(item: $selectedRelease) { release in
            ReleaseDetailView(release: release)
        }
    }
}

// MARK: - Section View
struct HomeSectionView: View {
    let section: DiscoverSection
    let onTap: (Release) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack {
                Text(section.title ?? "Раздел")
                    .font(AnixartFont.headline(18))
                    .foregroundColor(AnixartTheme.textPrimary)

                Spacer()

                Button(action: {}) {
                    Text("Все")
                        .font(AnixartFont.caption(13))
                        .foregroundColor(AnixartTheme.accent)
                }
            }
            .padding(.horizontal, 20)

            // Horizontal scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(section.releases ?? []) { release in
                        ReleaseCard(release: release, onTap: { onTap(release) })
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

// MARK: - Release Card
struct ReleaseCard: View {
    let release: Release
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Poster
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: URL(string: release.image ?? "")) { image in
                        image.resizable().aspectRatio(contentMode: .fill)
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AnixartTheme.surface)
                            .shimmer()
                    }
                    .frame(width: 140, height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Gradient overlay
                    LinearGradient(
                        colors: [.clear, AnixartTheme.background.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // Rating badge
                    if let rating = release.rating {
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9))
                                .foregroundColor(AnixartTheme.ratingGold)
                            Text(String(format: "%.1f", rating))
                                .font(AnixartFont.caption(11))
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AnixartTheme.background.opacity(0.7))
                        .cornerRadius(6)
                        .padding(8)
                    }
                }
                .frame(width: 140, height: 200)

                // Title
                Text(release.title ?? release.titleOrig ?? "—")
                    .font(AnixartFont.caption(13))
                    .fontWeight(.medium)
                    .foregroundColor(AnixartTheme.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .frame(width: 140, alignment: .leading)

                // Year + episodes
                HStack(spacing: 4) {
                    if let year = release.year {
                        Text(year)
                            .font(AnixartFont.caption(11))
                            .foregroundColor(AnixartTheme.textSecondary)
                    }
                    if let eps = release.episodes {
                        Text("• \(eps) эп.")
                            .font(AnixartFont.caption(11))
                            .foregroundColor(AnixartTheme.textMuted)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Skeleton Loading
struct HomeSkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            ForEach(0..<3, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 12) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(AnixartTheme.surface)
                        .frame(width: 140, height: 20)
                        .shimmer()
                        .padding(.horizontal, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(0..<5, id: \.self) { _ in
                                VStack(alignment: .leading, spacing: 8) {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(AnixartTheme.surface)
                                        .frame(width: 140, height: 200)
                                        .shimmer()
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(AnixartTheme.surface)
                                        .frame(width: 120, height: 14)
                                        .shimmer()
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(AnixartTheme.surface)
                                        .frame(width: 80, height: 12)
                                        .shimmer()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
        }
    }
}

// MARK: - Mock Data
extension DiscoverSection {
    static var mockSections: [DiscoverSection] = []
}

extension Release {
    static func mock(id: Int, title: String) -> Release {
        Release(
            id: id,
            title: title,
            titleOrig: nil,
            image: nil,
            description: "Описание аниме",
            year: "2024",
            status: ReleaseStatus(id: 1, value: "Онгоинг"),
            rating: Double.random(in: 6...10),
            genres: [Genre(id: 1, name: "Экшен"), Genre(id: 2, name: "Фэнтези")],
            episodes: Int.random(in: 1...24),
            episodesTotal: 24,
            type: ReleaseType(id: 1, value: "TV")
        )
    }
}
