import SwiftUI
import Combine

// MARK: - ViewModel
class ReleaseDetailViewModel: ObservableObject {
    @Published var release: Release
    @Published var episodes: [Episode] = []
    @Published var isLoadingEpisodes = false
    @Published var bookmarkStatus: BookmarkStatus? = nil

    private var cancellables = Set<AnyCancellable>()
    private let api = APIService.shared

    init(release: Release) {
        self.release = release
        loadEpisodes()
    }

    func loadEpisodes() {
        isLoadingEpisodes = true
        api.getEpisodes(releaseId: release.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoadingEpisodes = false
            } receiveValue: { [weak self] response in
                self?.episodes = response.content ?? []
                self?.isLoadingEpisodes = false
            }
            .store(in: &cancellables)
    }

    func addToBookmarks(status: BookmarkStatus) {
        bookmarkStatus = status
        api.addToBookmarks(releaseId: release.id, status: status.rawValue)
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { _ in }
            .store(in: &cancellables)
    }
}

// MARK: - Release Detail View
struct ReleaseDetailView: View {
    let release: Release
    @StateObject private var vm: ReleaseDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showEpisodes = false
    @State private var showBookmarkMenu = false
    @State private var selectedEpisode: Episode? = nil
    @State private var expandDescription = false

    init(release: Release) {
        self.release = release
        self._vm = StateObject(wrappedValue: ReleaseDetailViewModel(release: release))
    }

    var body: some View {
        ZStack(alignment: .top) {
            AnixartTheme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Hero poster
                    HeroPosterView(release: release)

                    // Content
                    VStack(alignment: .leading, spacing: 20) {
                        // Title block
                        TitleBlock(release: release)

                        // Action buttons
                        ActionButtons(vm: vm, showBookmarkMenu: $showBookmarkMenu)

                        Divider().background(AnixartTheme.surfaceElevated)

                        // Info rows
                        InfoGrid(release: release)

                        // Genres
                        if let genres = release.genres, !genres.isEmpty {
                            GenresRow(genres: genres)
                        }

                        Divider().background(AnixartTheme.surfaceElevated)

                        // Description
                        if let desc = release.description {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Описание")
                                    .font(AnixartFont.headline())
                                    .foregroundColor(AnixartTheme.textPrimary)

                                Text(desc)
                                    .font(AnixartFont.body())
                                    .foregroundColor(AnixartTheme.textSecondary)
                                    .lineLimit(expandDescription ? nil : 4)

                                if desc.count > 200 {
                                    Button(action: { expandDescription.toggle() }) {
                                        Text(expandDescription ? "Свернуть" : "Читать далее")
                                            .font(AnixartFont.caption())
                                            .foregroundColor(AnixartTheme.accent)
                                    }
                                }
                            }
                        }

                        Divider().background(AnixartTheme.surfaceElevated)

                        // Episodes section
                        EpisodesSection(vm: vm, selectedEpisode: $selectedEpisode)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }

            // Close button
            HStack {
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(AnixartTheme.background.opacity(0.7))
                        .clipShape(Circle())
                }
                .padding(.trailing, 16)
                .padding(.top, 52)
            }
        }
        .confirmationDialog("Добавить в список", isPresented: $showBookmarkMenu) {
            ForEach(BookmarkStatus.allCases, id: \.rawValue) { status in
                Button(status.title) {
                    vm.addToBookmarks(status: status)
                }
            }
            Button("Отмена", role: .cancel) {}
        }
        .sheet(item: $selectedEpisode) { episode in
            EpisodePlayerView(episode: episode, release: release)
        }
    }
}

// MARK: - Hero Poster
struct HeroPosterView: View {
    let release: Release

    var body: some View {
        ZStack(alignment: .bottom) {
            AsyncImage(url: URL(string: release.image ?? "")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle().fill(AnixartTheme.surface)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 380)
            .clipped()

            // Gradient
            LinearGradient(
                colors: [.clear, .clear, AnixartTheme.background],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 380)
        }
        .frame(height: 380)
    }
}

// MARK: - Title Block
struct TitleBlock: View {
    let release: Release

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(release.title ?? release.titleOrig ?? "—")
                .font(AnixartFont.title(26))
                .foregroundColor(AnixartTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            if let orig = release.titleOrig, release.title != nil {
                Text(orig)
                    .font(AnixartFont.body())
                    .foregroundColor(AnixartTheme.textSecondary)
            }

            HStack(spacing: 10) {
                if let rating = release.rating {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 13))
                            .foregroundColor(AnixartTheme.ratingGold)
                        Text(String(format: "%.1f", rating))
                            .font(AnixartFont.body())
                            .fontWeight(.semibold)
                            .foregroundColor(AnixartTheme.textPrimary)
                    }
                }

                if let status = release.status?.value {
                    TagBadge(text: status, color: AnixartTheme.watching)
                }

                if let type = release.type?.value {
                    TagBadge(text: type, color: AnixartTheme.accent)
                }
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Action Buttons
struct ActionButtons: View {
    @ObservedObject var vm: ReleaseDetailViewModel
    @Binding var showBookmarkMenu: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Play button
            Button(action: {}) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text("Смотреть")
                        .font(AnixartFont.headline())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AnixartTheme.accentGradient)
                .foregroundColor(.white)
                .cornerRadius(14)
            }

            // Bookmark button
            Button(action: { showBookmarkMenu = true }) {
                Image(systemName: vm.bookmarkStatus != nil ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 18))
                    .foregroundColor(vm.bookmarkStatus != nil ? AnixartTheme.accent : AnixartTheme.textSecondary)
                    .frame(width: 50, height: 50)
                    .background(AnixartTheme.surface)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(AnixartTheme.surfaceElevated, lineWidth: 1)
                    )
            }

            // Share
            Button(action: {}) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 18))
                    .foregroundColor(AnixartTheme.textSecondary)
                    .frame(width: 50, height: 50)
                    .background(AnixartTheme.surface)
                    .cornerRadius(14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(AnixartTheme.surfaceElevated, lineWidth: 1)
                    )
            }
        }
    }
}

// MARK: - Info Grid
struct InfoGrid: View {
    let release: Release

    var items: [(String, String)] {
        var list: [(String, String)] = []
        if let year = release.year { list.append(("Год", year)) }
        if let eps = release.episodes { list.append(("Серий", "\(eps) / \(release.episodesTotal ?? 0)")) }
        if let type = release.type?.value { list.append(("Тип", type)) }
        return list
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.0) { item in
                VStack(spacing: 4) {
                    Text(item.1)
                        .font(AnixartFont.body(15))
                        .fontWeight(.semibold)
                        .foregroundColor(AnixartTheme.textPrimary)
                    Text(item.0)
                        .font(AnixartFont.caption(12))
                        .foregroundColor(AnixartTheme.textMuted)
                }
                .frame(maxWidth: .infinity)

                if item.0 != items.last?.0 {
                    Divider().background(AnixartTheme.surfaceElevated).frame(height: 32)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Genres
struct GenresRow: View {
    let genres: [Genre]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(genres) { genre in
                    Text(genre.name ?? "")
                        .font(AnixartFont.caption(13))
                        .foregroundColor(AnixartTheme.accentLight)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(AnixartTheme.accent.opacity(0.1))
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(AnixartTheme.accent.opacity(0.3), lineWidth: 1)
                        )
                }
            }
        }
    }
}

// MARK: - Episodes Section
struct EpisodesSection: View {
    @ObservedObject var vm: ReleaseDetailViewModel
    @Binding var selectedEpisode: Episode?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Серии")
                    .font(AnixartFont.headline(18))
                    .foregroundColor(AnixartTheme.textPrimary)

                Spacer()

                if !vm.episodes.isEmpty {
                    Text("\(vm.episodes.count) серий")
                        .font(AnixartFont.caption())
                        .foregroundColor(AnixartTheme.textMuted)
                }
            }

            if vm.isLoadingEpisodes {
                HStack { Spacer(); ProgressView().tint(AnixartTheme.accent); Spacer() }
            } else if vm.episodes.isEmpty {
                Text("Серии не добавлены")
                    .font(AnixartFont.body())
                    .foregroundColor(AnixartTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 0) {
                    ForEach(vm.episodes.prefix(5)) { episode in
                        Button(action: { selectedEpisode = episode }) {
                            EpisodeRow(episode: episode)
                        }
                        .buttonStyle(.plain)

                        if episode.id != vm.episodes.prefix(5).last?.id {
                            Divider().background(AnixartTheme.surfaceElevated)
                        }
                    }
                }
                .anixartCard()

                if vm.episodes.count > 5 {
                    Button(action: {}) {
                        Text("Показать все \(vm.episodes.count) серий")
                            .font(AnixartFont.body())
                            .foregroundColor(AnixartTheme.accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AnixartTheme.accent.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            }
        }
    }
}

struct EpisodeRow: View {
    let episode: Episode

    var body: some View {
        HStack(spacing: 14) {
            Text("\(episode.position ?? 0)")
                .font(AnixartFont.mono())
                .foregroundColor(AnixartTheme.textMuted)
                .frame(width: 32, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text(episode.name ?? "Серия \(episode.position ?? 0)")
                    .font(AnixartFont.body())
                    .foregroundColor(AnixartTheme.textPrimary)
                if let watched = episode.isWatched, watched {
                    Text("Просмотрено")
                        .font(AnixartFont.caption(11))
                        .foregroundColor(AnixartTheme.watching)
                }
            }

            Spacer()

            Image(systemName: "play.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(episode.isWatched == true ? AnixartTheme.textMuted : AnixartTheme.accent)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Episode Player (stub)
struct EpisodePlayerView: View {
    let episode: Episode
    let release: Release
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 20) {
                // Simple video player placeholder
                ZStack {
                    Rectangle()
                        .fill(AnixartTheme.surface)
                        .aspectRatio(16/9, contentMode: .fit)
                        .cornerRadius(12)

                    VStack(spacing: 12) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(AnixartTheme.accent)

                        Text("Плеер")
                            .font(AnixartFont.body())
                            .foregroundColor(AnixartTheme.textSecondary)

                        Text("Интеграция с Kodik/Видеоплеером")
                            .font(AnixartFont.caption())
                            .foregroundColor(AnixartTheme.textMuted)
                    }
                }
                .padding()

                Text(episode.name ?? "Серия \(episode.position ?? 0)")
                    .font(AnixartFont.headline())
                    .foregroundColor(.white)

                Text(release.title ?? "")
                    .font(AnixartFont.body())
                    .foregroundColor(AnixartTheme.textSecondary)

                Button("Закрыть") { dismiss() }
                    .foregroundColor(AnixartTheme.accent)
            }
        }
    }
}
