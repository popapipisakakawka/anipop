import SwiftUI
import Combine

// MARK: - Feed View
struct FeedView: View {
    @State private var items: [FeedItem] = []
    @State private var isLoading = true
    @State private var page = 1
    private let api = APIService.shared

    var body: some View {
        NavigationStack {
            ZStack {
                AnixartTheme.background.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        if isLoading {
                            FeedSkeletonView()
                        } else {
                            ForEach(items) { item in
                                FeedCard(item: item)
                                    .padding(.horizontal, 16)
                            }
                        }
                    }
                    .padding(.vertical, 16)
                }
                .refreshable { loadFeed() }
            }
            .navigationTitle("Лента")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
        .onAppear { if items.isEmpty { loadFeed() } }
    }

    func loadFeed() {
        isLoading = true
        api.getFeed(page: 1)
            .receive(on: DispatchQueue.main)
            .sink { _ in isLoading = false } receiveValue: { response in
                items = response.content ?? []
                isLoading = false
            }
            .store(in: &Set<AnyCancellable>())
    }
}

struct FeedCard: View {
    let item: FeedItem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author
            HStack(spacing: 10) {
                Circle()
                    .fill(AnixartTheme.accent.opacity(0.3))
                    .frame(width: 38, height: 38)
                    .overlay(
                        Text(String(item.author?.login.prefix(1) ?? "A"))
                            .font(AnixartFont.headline())
                            .foregroundColor(AnixartTheme.accent)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.author?.login ?? "Аноним")
                        .font(AnixartFont.body())
                        .fontWeight(.semibold)
                        .foregroundColor(AnixartTheme.textPrimary)

                    if let date = item.publishDate {
                        Text(Date(timeIntervalSince1970: TimeInterval(date)).formatted(.relative(presentation: .named)))
                            .font(AnixartFont.caption(11))
                            .foregroundColor(AnixartTheme.textMuted)
                    }
                }

                Spacer()

                Image(systemName: "ellipsis")
                    .foregroundColor(AnixartTheme.textMuted)
            }

            // Image
            if let img = item.image {
                AsyncImage(url: URL(string: img)) { image in
                    image.resizable().aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle().fill(AnixartTheme.surface).shimmer()
                }
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Title
            if let title = item.title {
                Text(title)
                    .font(AnixartFont.headline(17))
                    .foregroundColor(AnixartTheme.textPrimary)
            }

            // Content
            if let content = item.content {
                Text(content)
                    .font(AnixartFont.body())
                    .foregroundColor(AnixartTheme.textSecondary)
                    .lineLimit(3)
            }

            // Actions
            HStack(spacing: 20) {
                FeedAction(icon: "heart", count: item.likes)
                FeedAction(icon: "bubble.left", count: item.comments)
                Spacer()
                Button(action: {}) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(AnixartTheme.textMuted)
                }
            }
        }
        .padding(16)
        .anixartCard()
    }
}

struct FeedAction: View {
    let icon: String
    let count: Int?

    var body: some View {
        Button(action: {}) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                if let count = count {
                    Text("\(count)")
                        .font(AnixartFont.caption(13))
                }
            }
            .foregroundColor(AnixartTheme.textSecondary)
        }
    }
}

struct FeedSkeletonView: View {
    var body: some View {
        VStack(spacing: 16) {
            ForEach(0..<4, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        Circle().fill(AnixartTheme.surface).frame(width: 38, height: 38).shimmer()
                        VStack(alignment: .leading, spacing: 4) {
                            RoundedRectangle(cornerRadius: 6).fill(AnixartTheme.surface).frame(width: 120, height: 14).shimmer()
                            RoundedRectangle(cornerRadius: 6).fill(AnixartTheme.surface).frame(width: 80, height: 11).shimmer()
                        }
                    }
                    RoundedRectangle(cornerRadius: 12).fill(AnixartTheme.surface).frame(maxWidth: .infinity).frame(height: 180).shimmer()
                    RoundedRectangle(cornerRadius: 6).fill(AnixartTheme.surface).frame(width: 200, height: 16).shimmer()
                }
                .padding(16)
                .anixartCard()
                .padding(.horizontal, 16)
            }
        }
    }
}

// MARK: - Schedule View
struct ScheduleView: View {
    @State private var schedule: [ScheduleDay] = []
    @State private var isLoading = true
    @State private var selectedDay = 0
    private let api = APIService.shared

    let dayNames = ["Вс", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб"]

    var body: some View {
        ZStack {
            AnixartTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Day tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(0..<7, id: \.self) { day in
                            Button(action: { selectedDay = day }) {
                                Text(dayNames[day])
                                    .font(AnixartFont.body(14))
                                    .fontWeight(selectedDay == day ? .semibold : .regular)
                                    .foregroundColor(selectedDay == day ? .white : AnixartTheme.textSecondary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedDay == day ? AnixartTheme.accentGradient : LinearGradient(colors: [AnixartTheme.surface], startPoint: .top, endPoint: .bottom))
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }

                Divider().background(AnixartTheme.surfaceElevated)

                if isLoading {
                    Spacer()
                    ProgressView().tint(AnixartTheme.accent)
                    Spacer()
                } else {
                    let dayReleases = schedule.first(where: { $0.day == selectedDay })?.releases ?? []
                    if dayReleases.isEmpty {
                        VStack(spacing: 16) {
                            Spacer()
                            Image(systemName: "calendar.badge.exclamationmark")
                                .font(.system(size: 48))
                                .foregroundColor(AnixartTheme.textMuted)
                            Text("Нет новых серий")
                                .font(AnixartFont.body())
                                .foregroundColor(AnixartTheme.textSecondary)
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(dayReleases) { release in
                                    ReleaseListRow(release: release)
                                    Divider().background(AnixartTheme.surfaceElevated).padding(.leading, 76)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Расписание")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .onAppear { loadSchedule() }
    }

    func loadSchedule() {
        api.getSchedule()
            .receive(on: DispatchQueue.main)
            .sink { _ in isLoading = false } receiveValue: { response in
                schedule = response.schedule ?? []
                isLoading = false
            }
            .store(in: &Set<AnyCancellable>())
    }
}

// MARK: - Notifications View
struct NotificationsView: View {
    @State private var notifications: [AppNotification] = []
    @State private var isLoading = true
    @Environment(\.dismiss) private var dismiss
    private let api = APIService.shared

    var body: some View {
        NavigationStack {
            ZStack {
                AnixartTheme.background.ignoresSafeArea()

                if isLoading {
                    ProgressView().tint(AnixartTheme.accent)
                } else if notifications.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "bell.slash")
                            .font(.system(size: 52))
                            .foregroundColor(AnixartTheme.textMuted)
                        Text("Нет уведомлений")
                            .font(AnixartFont.body())
                            .foregroundColor(AnixartTheme.textSecondary)
                    }
                } else {
                    List(notifications) { notif in
                        NotificationRow(notification: notif)
                            .listRowBackground(AnixartTheme.surface)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Уведомления")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(AnixartTheme.accent)
                }
            }
            .preferredColorScheme(.dark)
        }
        .onAppear { loadNotifications() }
    }

    func loadNotifications() {
        api.getNotifications(page: 1)
            .receive(on: DispatchQueue.main)
            .sink { _ in isLoading = false } receiveValue: { response in
                notifications = response.content ?? []
                isLoading = false
            }
            .store(in: &Set<AnyCancellable>())
    }
}

struct NotificationRow: View {
    let notification: AppNotification

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(notification.isRead == true ? AnixartTheme.textMuted.opacity(0.2) : AnixartTheme.accent.opacity(0.2))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "bell.fill")
                        .foregroundColor(notification.isRead == true ? AnixartTheme.textMuted : AnixartTheme.accent)
                        .font(.system(size: 18))
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(notification.message ?? "Уведомление")
                    .font(AnixartFont.body())
                    .foregroundColor(notification.isRead == true ? AnixartTheme.textSecondary : AnixartTheme.textPrimary)
                    .lineLimit(2)

                if let date = notification.date {
                    Text(Date(timeIntervalSince1970: TimeInterval(date)).formatted(.relative(presentation: .named)))
                        .font(AnixartFont.caption(11))
                        .foregroundColor(AnixartTheme.textMuted)
                }
            }

            Spacer()

            if notification.isRead != true {
                Circle()
                    .fill(AnixartTheme.accent)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                AnixartTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Avatar
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(AnixartTheme.accentGlow)
                                    .frame(width: 90, height: 90)
                                    .blur(radius: 16)

                                AsyncImage(url: URL(string: authService.currentUser?.avatar ?? "")) { image in
                                    image.resizable().aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    ZStack {
                                        Circle().fill(AnixartTheme.surface)
                                        Text(String(authService.currentUser?.login.prefix(1) ?? "?"))
                                            .font(.system(size: 36, weight: .bold))
                                            .foregroundColor(AnixartTheme.accent)
                                    }
                                }
                                .frame(width: 88, height: 88)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(AnixartTheme.accent.opacity(0.5), lineWidth: 2))
                            }

                            Text(authService.currentUser?.login ?? "Пользователь")
                                .font(AnixartFont.title(22))
                                .foregroundColor(AnixartTheme.textPrimary)
                        }
                        .padding(.top, 20)

                        // Stats
                        if let sizes = authService.currentUser?.listSize {
                            ProfileStatsRow(sizes: sizes)
                                .padding(.horizontal, 16)
                        }

                        // Menu items
                        VStack(spacing: 0) {
                            ProfileMenuItem(icon: "person.circle", title: "Профиль") {}
                            Divider().background(AnixartTheme.surfaceElevated).padding(.leading, 52)
                            ProfileMenuItem(icon: "bookmark.fill", title: "Списки") {}
                            Divider().background(AnixartTheme.surfaceElevated).padding(.leading, 52)
                            ProfileMenuItem(icon: "clock.fill", title: "История просмотров") {}
                            Divider().background(AnixartTheme.surfaceElevated).padding(.leading, 52)
                            ProfileMenuItem(icon: "person.2.fill", title: "Друзья") {}
                            Divider().background(AnixartTheme.surfaceElevated).padding(.leading, 52)
                            ProfileMenuItem(icon: "gearshape.fill", title: "Настройки") { showSettings = true }
                            Divider().background(AnixartTheme.surfaceElevated).padding(.leading, 52)
                            ProfileMenuItem(icon: "rectangle.portrait.and.arrow.right", title: "Выйти", color: .red) {
                                authService.signOut()
                            }
                        }
                        .anixartCard()
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
    }
}

struct ProfileStatsRow: View {
    let sizes: ProfileListSize

    var body: some View {
        HStack(spacing: 0) {
            ProfileStat(value: sizes.watching ?? 0, label: "Смотрю", color: AnixartTheme.watching)
            ProfileStat(value: sizes.completed ?? 0, label: "Просмотрено", color: AnixartTheme.completed)
            ProfileStat(value: sizes.planned ?? 0, label: "Планирую", color: AnixartTheme.planned)
            ProfileStat(value: sizes.dropped ?? 0, label: "Брошено", color: AnixartTheme.dropped)
        }
        .padding(.vertical, 12)
        .anixartCard()
    }
}

struct ProfileStat: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(AnixartFont.title(20))
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(label)
                .font(AnixartFont.caption(11))
                .foregroundColor(AnixartTheme.textMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    var color: Color = AnixartTheme.textPrimary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color == AnixartTheme.textPrimary ? AnixartTheme.accent : color)
                    .frame(width: 24)
                    .padding(.leading, 14)

                Text(title)
                    .font(AnixartFont.body())
                    .foregroundColor(color)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(AnixartTheme.textMuted)
                    .padding(.trailing, 14)
            }
            .padding(.vertical, 14)
        }
    }
}
