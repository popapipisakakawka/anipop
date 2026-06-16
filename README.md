# Anixart iOS

iOS-версия приложения Anixart, написанная на **Swift + SwiftUI**.

## Структура проекта

```
AnixartIOS/
├── AnixartApp.swift              # Точка входа (@main)
├── Models/
│   └── Models.swift             # Все модели данных (Release, Profile, Episode...)
├── Services/
│   ├── APIService.swift         # HTTP-клиент + все эндпоинты
│   └── AuthService.swift        # Управление авторизацией
├── Utils/
│   ├── AppState.swift           # Глобальное состояние приложения
│   └── Theme.swift              # Цвета, типографика, модификаторы
└── Views/
    ├── ContentView.swift         # Корневой view (auth/main роутинг)
    ├── MainTabView.swift         # Tab bar (5 вкладок)
    ├── Auth/
    │   └── AuthView.swift        # Вход / регистрация
    ├── Home/
    │   └── HomeView.swift        # Главная + карточки аниме
    ├── Search/
    │   └── SearchView.swift      # Поиск аниме, профилей
    ├── Release/
    │   └── ReleaseDetailView.swift  # Страница аниме + эпизоды
    ├── Bookmarks/
    │   └── BookmarksView.swift   # Закладки по статусам
    └── Feed/
        └── FeedAndOtherViews.swift  # Лента, Расписание, Уведомления, Профиль
```

## Возможности

| Экран | Статус |
|-------|--------|
| Авторизация (логин/пароль) | ✅ |
| Регистрация | ✅ |
| Главная (Discover) | ✅ |
| Поиск аниме | ✅ |
| Страница аниме | ✅ |
| Список серий | ✅ |
| Закладки (5 статусов) | ✅ |
| Лента / Статьи | ✅ |
| Расписание | ✅ |
| Уведомления | ✅ |
| Профиль | ✅ |
| VK / Telegram / Google auth | 🔧 Заготовка |
| Видеоплеер (Kodik) | 🔧 Заготовка |

## API

Использует официальный API Anixart:
- Base URL: `https://api-s.anixsekai.com`
- Авторизация: Bearer token (хранится в UserDefaults)

## Как открыть в Xcode

1. Создайте новый проект в Xcode: **File → New → Project → iOS App**
2. Выберите **SwiftUI**, язык **Swift**
3. Замените содержимое папки проекта файлами из этого архива
4. Нажмите **Run** (⌘R)

### Требования
- Xcode 15+
- iOS 17+
- Swift 5.9+

## Как создать .ipa

1. Откройте проект в Xcode
2. Настройте **Bundle ID** и **Team** в настройках проекта
3. **Product → Archive**
4. **Distribute App → Ad Hoc** (для тестирования) или **App Store**

> Для подписи нужен Apple Developer аккаунт ($99/год)

## Дизайн

Тёмная тема в стиле оригинального Anixart:
- Основной цвет: `#0E0E14` (глубокий тёмный)
- Акцент: `#7B61FF` (фиолетовый)
- Поверхности: `#1A1A26`, `#22223A`

## Дальнейшая разработка

- [ ] Интеграция видеоплеера (AVPlayer/Kodik WebView)
- [ ] VK OAuth
- [ ] Telegram OAuth
- [ ] Push-уведомления (FCM → APNs)
- [ ] Офлайн-кэш (CoreData/SwiftData)
- [ ] Виджеты расписания
- [ ] Коллекции и каналы
- [ ] Фильтры и жанры
