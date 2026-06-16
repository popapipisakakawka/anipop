import SwiftUI

@main
struct AnixartApp: App {
    @StateObject private var authService = AuthService()
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(appState)
                .preferredColorScheme(.dark)
        }
    }
}
