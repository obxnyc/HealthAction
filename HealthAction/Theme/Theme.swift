import SwiftUI

/// Athletic, disciplined, dark. Warm iron-black surfaces, chalk-white text, and a
/// gold accent that fills as targets are hit.
enum Theme {
    static let ironBlack = Color(red: 0.07, green: 0.07, blue: 0.075)
    static let surface = Color(red: 0.12, green: 0.12, blue: 0.13)
    static let surfaceHigh = Color(red: 0.16, green: 0.16, blue: 0.17)

    static let chalk = Color(red: 0.96, green: 0.96, blue: 0.94)
    static let chalkDim = Color(red: 0.60, green: 0.60, blue: 0.58)

    static let gold = Color(red: 0.82, green: 0.66, blue: 0.30)
    static let goldBright = Color(red: 0.96, green: 0.80, blue: 0.42)

    static let hairline = Color.white.opacity(0.08)
    static let good = Color(red: 0.42, green: 0.76, blue: 0.44)
    static let danger = Color(red: 0.85, green: 0.36, blue: 0.32)

    /// Big scoreboard number style.
    static func scoreboard(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy, design: .rounded).monospacedDigit()
    }

    static let goldGradient = LinearGradient(
        colors: [gold, goldBright],
        startPoint: .leading, endPoint: .trailing)
}

extension View {
    /// Standard card surface used across the app.
    func cardSurface(cornerRadius: CGFloat = 18) -> some View {
        self
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Theme.hairline, lineWidth: 1)
            )
    }
}
