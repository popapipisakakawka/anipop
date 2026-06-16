import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var selectedTab: TabItem = .home
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false

    func showError(_ message: String) {
        errorMessage = message
        showError = true
    }
}

enum TabItem: Int, CaseIterable {
    case home = 0
    case search
    case bookmarks
    case feed
    case profile

    var title: String {
        switch self {
        case .home: return "Главная"
        case .search: return "Поиск"
        case .bookmarks: return "Закладки"
        case .feed: return "Лента"
        case .profile: return "Профиль"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .bookmarks: return "bookmark.fill"
        case .feed: return "newspaper.fill"
        case .profile: return "person.fill"
        }
    }
}
