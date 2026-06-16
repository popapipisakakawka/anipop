import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Главная", systemImage: "house.fill")
                }
                .tag(TabItem.home)

            SearchView()
                .tabItem {
                    Label("Поиск", systemImage: "magnifyingglass")
                }
                .tag(TabItem.search)

            BookmarksView()
                .tabItem {
                    Label("Закладки", systemImage: "bookmark.fill")
                }
                .tag(TabItem.bookmarks)

            FeedView()
                .tabItem {
                    Label("Лента", systemImage: "newspaper.fill")
                }
                .tag(TabItem.feed)

            ProfileView()
                .tabItem {
                    Label("Профиль", systemImage: "person.fill")
                }
                .tag(TabItem.profile)
        }
        .tint(AnixartTheme.accent)
        .preferredColorScheme(.dark)
    }
}
