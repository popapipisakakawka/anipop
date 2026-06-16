import SwiftUI

// MARK: - Anixart Design System
// Dark purple-blue theme matching Anixart Android app

struct AnixartTheme {
    // Primary palette
    static let background = Color(hex: "#0E0E14")        // Deep dark
    static let surface = Color(hex: "#1A1A26")           // Card surface
    static let surfaceElevated = Color(hex: "#22223A")   // Elevated card
    static let accent = Color(hex: "#7B61FF")            // Purple accent
    static let accentLight = Color(hex: "#A48FFF")       // Lighter purple
    static let accentGlow = Color(hex: "#7B61FF").opacity(0.3)

    // Text
    static let textPrimary = Color(hex: "#EEEEFF")
    static let textSecondary = Color(hex: "#9090B8")
    static let textMuted = Color(hex: "#5A5A80")

    // Status colors
    static let watching = Color(hex: "#4CAF50")
    static let completed = Color(hex: "#2196F3")
    static let planned = Color(hex: "#FF9800")
    static let dropped = Color(hex: "#F44336")
    static let onHold = Color(hex: "#9E9E9E")

    // Rating
    static let ratingGold = Color(hex: "#FFD700")

    // Gradients
    static let cardGradient = LinearGradient(
        colors: [Color.clear, Color(hex: "#0E0E14").opacity(0.95)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let accentGradient = LinearGradient(
        colors: [Color(hex: "#7B61FF"), Color(hex: "#5240CC")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
struct AnixartFont {
    static func title(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .default)
    }
    static func headline(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .semibold)
    }
    static func body(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .regular)
    }
    static func caption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .regular)
    }
    static func mono(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }
}

// MARK: - Reusable Modifiers
struct AnixartCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(AnixartTheme.surface)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AnixartTheme.surfaceElevated, lineWidth: 1)
            )
    }
}

extension View {
    func anixartCard() -> some View {
        modifier(AnixartCardModifier())
    }
}

// MARK: - Shimmer loading effect
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: .clear, location: phase - 0.3),
                        .init(color: AnixartTheme.surfaceElevated.opacity(0.6), location: phase),
                        .init(color: .clear, location: phase + 0.3)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .blendMode(.overlay)
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 1.3
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}
