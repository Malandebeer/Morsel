import SwiftUI

enum MorselTheme {
    /// Deep kitchen dusk — olive ink
    static let ink = Color(red: 0.08, green: 0.11, blue: 0.08)
    /// Soft parchment mist
    static let parchment = Color(red: 0.91, green: 0.88, blue: 0.82)
    /// Sage leaf accent
    static let leaf = Color(red: 0.48, green: 0.62, blue: 0.42)
    /// Warm fig for calories emphasis
    static let fig = Color(red: 0.72, green: 0.34, blue: 0.30)
    /// Soft moss secondary
    static let moss = Color(red: 0.28, green: 0.38, blue: 0.26)
    /// Muted stone for secondary text
    static let stone = Color(red: 0.62, green: 0.64, blue: 0.58)
    /// Soft highlight
    static let glow = Color(red: 0.78, green: 0.72, blue: 0.52).opacity(0.35)

    static let display = Font.system(.largeTitle, design: .serif).weight(.semibold)
    static let title = Font.system(.title2, design: .serif).weight(.semibold)
    static let body = Font.system(.body, design: .rounded)
    static let caption = Font.system(.caption, design: .rounded).weight(.medium)
    static let metric = Font.system(.largeTitle, design: .rounded).weight(.bold)
}

extension View {
    func morselScreenPadding() -> some View {
        padding(.horizontal, 22)
            .padding(.top, 8)
    }
}
