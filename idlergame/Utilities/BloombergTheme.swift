import SwiftUI

/// Centralized Bloomberg Terminal color palette and surface styling for the app.
enum BloombergTheme {
    // MARK: - Backgrounds & Surfaces

    /// Classic pure-black terminal canvas.
    static let background = Color(red: 0.0, green: 0.0, blue: 0.0)

    /// Elevated dark charcoal surface for terminal cards and data panels.
    static let surface = Color(red: 0.071, green: 0.078, blue: 0.094)

    /// Slightly brighter surface for badges, pills, and disabled controls.
    static let surfaceElevated = Color(red: 0.118, green: 0.129, blue: 0.157)

    /// Crisp 1pt hairline border separating terminal panels.
    static let border = Color(red: 0.200, green: 0.224, blue: 0.267)

    // MARK: - Terminal Accents

    /// Signature Bloomberg Terminal orange/amber for primary headers and active controls.
    static let amber = Color(red: 1.0, green: 0.584, blue: 0.0)

    /// Bright amber highlight for key numeric balances and primary action gradients.
    static let amberBright = Color(red: 1.0, green: 0.702, blue: 0.102)

    /// Positive ticker green for active yields, owned states, and buy actions.
    static let green = Color(red: 0.0, green: 0.824, blue: 0.416)

    /// Terminal cyan for multipliers, prestige metrics, and secondary telemetry.
    static let cyan = Color(red: 0.161, green: 0.714, blue: 0.965)

    /// Negative ticker red for destructive actions and alerts.
    static let red = Color(red: 1.0, green: 0.271, blue: 0.227)

    // MARK: - Text Hierarchy

    static let textPrimary = Color(red: 0.949, green: 0.957, blue: 0.973)
    static let textSecondary = Color(red: 0.557, green: 0.588, blue: 0.639)
    static let textMuted = Color(red: 0.380, green: 0.412, blue: 0.463)
}

extension View {
    /// Applies a dark Bloomberg Terminal panel surface with a crisp hairline border.
    func terminalCard(cornerRadius: CGFloat = 12, borderColor: Color = BloombergTheme.border) -> some View {
        self
            .background(
                BloombergTheme.surface,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: 1)
            )
    }
}
