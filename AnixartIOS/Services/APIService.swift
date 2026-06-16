import Foundation
import Combine

// MARK: - API Configuration
struct APIConfig {
    static let baseURL = "https://api-s.anixsekai.com"
    static let appURL = "https://anixart-app.com"

    // User-Agent to match Android app
    static let userAgent = "Anixart/9.0-beta-12 (iOS; Swift)"
}

// MARK: - API Error
enum APIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(Int, String?)
    case unauthorized
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Неверный URL"
        case .noData: return "Нет данных"
        case .decodingError(let e): return "Ошибка декодирования: \(e.localizedDescription)"
        case .serverError(let code, let msg): return "Ошибка сервера \(code): \(msg ?? "")"
        case .unauthorized: return "Требуется авторизация"
        case .networkError(let e): return "Ошибка сети: \(e.localizedDescription)"
        }
    }
}

// MARK: - API Response Wrapper
struct APIResponse<T: Decodable>: Decodable {
    let code: Int?
    let error: String?
    let data: T?

    // Generic content field — different endpoints use different keys
    enum CodingKeys: String, CodingKey {
        case code
        case error
        case data = "content"
    }
}

// MARK: - API Service
class APIService: ObservableObject {
    static let shared = APIService()

    private var cancellables = Set<AnyCancellable>()
    private var authToken: String? {
        get { UserDefaults.standard.string(forKey: "auth_token") }
        set { UserDefaults.standard.set(newValue, forKey: "auth_token") }
    }

    private func buildRequest(_ path: String, method: String = "GET", body: Data? = nil) throws -> URLRequest {
        guard let url = URL(string: APIConfig.baseURL + path) else {
            throw APIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(APIConfig.userAgent, forHTTPHeaderField: "User-Agent")
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = body
        return request
    }

    func fetch<T: Decodable>(_ path: String, method: String = "GET", body: Data? = nil) -> AnyPublisher<T, APIError> {
        let request: URLRequest
        do {
            request = try buildRequest(path, method: method, body: body)
        } catch {
            return Fail(error: APIError.invalidURL).eraseToAnyPublisher()
        }

        return URLSession.shared.dataTaskPublisher(for: request)
            .mapError { APIError.networkError($0) }
            .flatMap { data, response -> AnyPublisher<T, APIError> in
                guard let httpResponse = response as? HTTPURLResponse else {
                    return Fail(error: APIError.noData).eraseToAnyPublisher()
                }
                if httpResponse.statusCode == 401 {
                    return Fail(error: APIError.unauthorized).eraseToAnyPublisher()
                }
                if httpResponse.statusCode >= 400 {
                    let msg = String(data: data, encoding: .utf8)
                    return Fail(error: APIError.serverError(httpResponse.statusCode, msg)).eraseToAnyPublisher()
                }
                return Just(data)
                    .decode(type: T.self, decoder: JSONDecoder())
                    .mapError { APIError.decodingError($0) }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    func setAuthToken(_ token: String) {
        authToken = token
    }

    func clearAuthToken() {
        authToken = nil
    }

    var hasToken: Bool { authToken != nil }
}

// MARK: - Endpoints
extension APIService {
    // Auth
    func signIn(login: String, password: String) -> AnyPublisher<AuthResponse, APIError> {
        let body = try? JSONEncoder().encode(LoginRequest(login: login, password: password))
        return fetch("/auth/signIn", method: "POST", body: body)
    }

    func signUp(login: String, email: String, password: String) -> AnyPublisher<AuthResponse, APIError> {
        let body = try? JSONEncoder().encode(RegisterRequest(login: login, email: email, password: password))
        return fetch("/auth/signUp", method: "POST", body: body)
    }

    // Releases
    func getReleases(page: Int) -> AnyPublisher<ReleasesResponse, APIError> {
        return fetch("/release/all/\(page)")
    }

    func getRelease(id: Int) -> AnyPublisher<ReleaseDetailResponse, APIError> {
        return fetch("/release/\(id)")
    }

    func searchReleases(query: String, page: Int) -> AnyPublisher<ReleasesResponse, APIError> {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return fetch("/search/releases/\(encoded)/\(page)")
    }

    // Schedule
    func getSchedule() -> AnyPublisher<ScheduleResponse, APIError> {
        return fetch("/schedule/all")
    }

    // Profile
    func getProfile(id: Int) -> AnyPublisher<ProfileResponse, APIError> {
        return fetch("/profile/\(id)")
    }

    func getMyProfile() -> AnyPublisher<ProfileResponse, APIError> {
        return fetch("/profile/me")
    }

    // Bookmarks
    func getBookmarks(status: Int, page: Int) -> AnyPublisher<ReleasesResponse, APIError> {
        return fetch("/profile/list/all/\(status)/\(page)")
    }

    func addToBookmarks(releaseId: Int, status: Int) -> AnyPublisher<BaseResponse, APIError> {
        return fetch("/profile/list/add/\(status)/\(releaseId)", method: "POST")
    }

    // Feed
    func getFeed(page: Int) -> AnyPublisher<FeedResponse, APIError> {
        return fetch("/feed/all/\(page)")
    }

    func getMyFeed(page: Int) -> AnyPublisher<FeedResponse, APIError> {
        return fetch("/feed/my/\(page)")
    }

    // Episodes
    func getEpisodes(releaseId: Int) -> AnyPublisher<EpisodesResponse, APIError> {
        return fetch("/episode/\(releaseId)/1/1")
    }

    func markEpisodeWatched(releaseId: Int, sourceId: Int, position: Int) -> AnyPublisher<BaseResponse, APIError> {
        return fetch("/episode/watch/\(releaseId)/\(sourceId)/\(position)", method: "POST")
    }

    // Notifications
    func getNotifications(page: Int) -> AnyPublisher<NotificationsResponse, APIError> {
        return fetch("/notification/all/\(page)")
    }

    // Discover
    func getDiscover() -> AnyPublisher<DiscoverResponse, APIError> {
        return fetch("/discover/all")
    }
}

// MARK: - Request Models
struct LoginRequest: Encodable {
    let login: String
    let password: String
}

struct RegisterRequest: Encodable {
    let login: String
    let email: String
    let password: String
}
