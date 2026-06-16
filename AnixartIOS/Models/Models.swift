import Foundation

// MARK: - Base
struct BaseResponse: Decodable {
    let code: Int?
    let error: String?
}

// MARK: - Auth
struct AuthResponse: Decodable {
    let code: Int?
    let error: String?
    let token: String?
    let profile: Profile?
}

// MARK: - Profile
struct Profile: Decodable, Identifiable {
    let id: Int
    let login: String
    let avatar: String?
    let regDate: Int?
    let experience: Int?
    let listSize: ProfileListSize?

    enum CodingKeys: String, CodingKey {
        case id, login, avatar
        case regDate = "reg_date"
        case experience
        case listSize = "list_size"
    }
}

struct ProfileListSize: Decodable {
    let watching: Int?
    let completed: Int?
    let planned: Int?
    let dropped: Int?
    let hold: Int?
}

struct ProfileResponse: Decodable {
    let code: Int?
    let error: String?
    let profile: Profile?
}

// MARK: - Release (Anime)
struct Release: Decodable, Identifiable {
    let id: Int
    let title: String?
    let titleOrig: String?
    let image: String?
    let description: String?
    let year: String?
    let status: ReleaseStatus?
    let rating: Double?
    let genres: [Genre]?
    let episodes: Int?
    let episodesTotal: Int?
    let type: ReleaseType?

    enum CodingKeys: String, CodingKey {
        case id, title, image, description, year, status, rating, genres, episodes, type
        case titleOrig = "title_orig"
        case episodesTotal = "episodes_total"
    }
}

struct ReleaseStatus: Decodable {
    let id: Int?
    let value: String?
}

struct ReleaseType: Decodable {
    let id: Int?
    let value: String?
}

struct Genre: Decodable, Identifiable {
    let id: Int
    let name: String?
}

struct ReleasesResponse: Decodable {
    let code: Int?
    let error: String?
    let content: [Release]?
    let pages: Int?
}

struct ReleaseDetailResponse: Decodable {
    let code: Int?
    let error: String?
    let release: Release?
}

// MARK: - Episode
struct Episode: Decodable, Identifiable {
    let id: Int
    let position: Int?
    let name: String?
    let source: [EpisodeSource]?
    let isWatched: Bool?

    enum CodingKeys: String, CodingKey {
        case id, position, name, source
        case isWatched = "is_watched"
    }
}

struct EpisodeSource: Decodable, Identifiable {
    let id: Int
    let type: Int?
    let url: String?
    let hd: String?
    let sd: String?
    let fhd: String?
}

struct EpisodesResponse: Decodable {
    let code: Int?
    let error: String?
    let content: [Episode]?
}

// MARK: - Schedule
struct ScheduleDay: Decodable, Identifiable {
    let id = UUID()
    let day: Int?
    let releases: [Release]?

    enum CodingKeys: String, CodingKey {
        case day, releases
    }
}

struct ScheduleResponse: Decodable {
    let code: Int?
    let error: String?
    let schedule: [ScheduleDay]?
}

// MARK: - Feed / Articles
struct FeedItem: Decodable, Identifiable {
    let id: Int
    let title: String?
    let content: String?
    let image: String?
    let publishDate: Int?
    let author: Profile?
    let likes: Int?
    let comments: Int?

    enum CodingKeys: String, CodingKey {
        case id, title, content, image, author, likes, comments
        case publishDate = "publish_date"
    }
}

struct FeedResponse: Decodable {
    let code: Int?
    let error: String?
    let content: [FeedItem]?
    let pages: Int?
}

// MARK: - Notification
struct AppNotification: Decodable, Identifiable {
    let id: Int
    let type: Int?
    let message: String?
    let date: Int?
    let isRead: Bool?
    let release: Release?

    enum CodingKeys: String, CodingKey {
        case id, type, message, date, release
        case isRead = "is_read"
    }
}

struct NotificationsResponse: Decodable {
    let code: Int?
    let error: String?
    let content: [AppNotification]?
}

// MARK: - Discover / Home
struct DiscoverSection: Decodable, Identifiable {
    let id = UUID()
    let type: Int?
    let title: String?
    let releases: [Release]?

    enum CodingKeys: String, CodingKey {
        case type, title, releases
    }
}

struct DiscoverResponse: Decodable {
    let code: Int?
    let error: String?
    let content: [DiscoverSection]?
}

// MARK: - Bookmark Status
enum BookmarkStatus: Int, CaseIterable {
    case watching = 1
    case completed = 2
    case planned = 3
    case dropped = 4
    case hold = 5

    var title: String {
        switch self {
        case .watching: return "Смотрю"
        case .completed: return "Просмотрено"
        case .planned: return "Буду смотреть"
        case .dropped: return "Брошено"
        case .hold: return "Отложено"
        }
    }

    var icon: String {
        switch self {
        case .watching: return "play.circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .planned: return "clock.fill"
        case .dropped: return "xmark.circle.fill"
        case .hold: return "pause.circle.fill"
        }
    }
}
