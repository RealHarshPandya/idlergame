import Observation
import SwiftUI

/// Color tokens for a selectable app theme.
struct ThemePalette: Sendable {
    let background: Color
    let surface: Color
    let surfaceElevated: Color
    let border: Color
    let primary: Color
    let primaryBright: Color
    let positive: Color
    let secondaryAccent: Color
    let destructive: Color
    let textPrimary: Color
    let textSecondary: Color
    let textMuted: Color
    let onPrimaryText: Color
    let onPositiveText: Color
    let onSecondaryAccentText: Color
    let colorScheme: ColorScheme
}

/// Available visual themes selectable from the Main Menu.
enum AppTheme: String, CaseIterable, Identifiable, Codable, Sendable {
    case bloomberg
    case viceCity
    case midnightCosmic
    case phosphorCRT
    case daylightDesk

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bloomberg:
            "Bloomberg Terminal"
        case .viceCity:
            "Vice City"
        case .midnightCosmic:
            "Midnight Cosmic"
        case .phosphorCRT:
            "Phosphor CRT"
        case .daylightDesk:
            "Daylight Desk"
        }
    }

    var subtitle: String {
        switch self {
        case .bloomberg:
            "Pure black canvas with signature amber, ticker green, and cyan."
        case .viceCity:
            "GTA VI neon sunset pink, ocean teal, and twilight palm violet."
        case .midnightCosmic:
            "Deep slate indigo with violet highlights and emerald yields."
        case .phosphorCRT:
            "Classic monochrome green terminal on dark obsidian."
        case .daylightDesk:
            "Crisp light paper surface with high-contrast indigo accents."
        }
    }

    var palette: ThemePalette {
        switch self {
        case .bloomberg:
            ThemePalette(
                background: BloombergTheme.background,
                surface: BloombergTheme.surface,
                surfaceElevated: BloombergTheme.surfaceElevated,
                border: BloombergTheme.border,
                primary: BloombergTheme.amber,
                primaryBright: BloombergTheme.amberBright,
                positive: BloombergTheme.green,
                secondaryAccent: BloombergTheme.cyan,
                destructive: BloombergTheme.red,
                textPrimary: BloombergTheme.textPrimary,
                textSecondary: BloombergTheme.textSecondary,
                textMuted: BloombergTheme.textMuted,
                onPrimaryText: .black,
                onPositiveText: .black,
                onSecondaryAccentText: .black,
                colorScheme: .dark
            )
        case .viceCity:
            ThemePalette(
                background: Color(red: 0.071, green: 0.031, blue: 0.122),
                surface: Color(red: 0.118, green: 0.063, blue: 0.200),
                surfaceElevated: Color(red: 0.169, green: 0.094, blue: 0.278),
                border: Color(red: 0.294, green: 0.157, blue: 0.439),
                primary: Color(red: 1.000, green: 0.310, blue: 0.639),
                primaryBright: Color(red: 1.000, green: 0.541, blue: 0.784),
                positive: Color(red: 0.000, green: 0.898, blue: 0.690),
                secondaryAccent: Color(red: 1.000, green: 0.722, blue: 0.302),
                destructive: Color(red: 1.000, green: 0.302, blue: 0.427),
                textPrimary: Color(red: 1.000, green: 0.961, blue: 0.980),
                textSecondary: Color(red: 0.769, green: 0.659, blue: 0.871),
                textMuted: Color(red: 0.490, green: 0.380, blue: 0.600),
                onPrimaryText: .black,
                onPositiveText: .black,
                onSecondaryAccentText: .black,
                colorScheme: .dark
            )
        case .midnightCosmic:
            ThemePalette(
                background: Color(red: 0.043, green: 0.059, blue: 0.102),
                surface: Color(red: 0.086, green: 0.110, blue: 0.180),
                surfaceElevated: Color(red: 0.133, green: 0.165, blue: 0.259),
                border: Color(red: 0.212, green: 0.255, blue: 0.376),
                primary: Color(red: 0.506, green: 0.549, blue: 0.973),
                primaryBright: Color(red: 0.647, green: 0.706, blue: 0.988),
                positive: Color(red: 0.204, green: 0.827, blue: 0.600),
                secondaryAccent: Color(red: 0.753, green: 0.518, blue: 0.988),
                destructive: Color(red: 0.973, green: 0.443, blue: 0.443),
                textPrimary: Color(red: 0.945, green: 0.961, blue: 0.988),
                textSecondary: Color(red: 0.580, green: 0.639, blue: 0.722),
                textMuted: Color(red: 0.392, green: 0.455, blue: 0.545),
                onPrimaryText: .white,
                onPositiveText: .black,
                onSecondaryAccentText: .black,
                colorScheme: .dark
            )
        case .phosphorCRT:
            ThemePalette(
                background: Color(red: 0.012, green: 0.031, blue: 0.016),
                surface: Color(red: 0.039, green: 0.078, blue: 0.047),
                surfaceElevated: Color(red: 0.071, green: 0.133, blue: 0.082),
                border: Color(red: 0.118, green: 0.275, blue: 0.149),
                primary: Color(red: 0.000, green: 0.890, blue: 0.380),
                primaryBright: Color(red: 0.220, green: 1.000, blue: 0.510),
                positive: Color(red: 0.220, green: 1.000, blue: 0.510),
                secondaryAccent: Color(red: 0.000, green: 0.898, blue: 1.000),
                destructive: Color(red: 1.000, green: 0.302, blue: 0.302),
                textPrimary: Color(red: 0.835, green: 0.988, blue: 0.875),
                textSecondary: Color(red: 0.447, green: 0.714, blue: 0.510),
                textMuted: Color(red: 0.275, green: 0.467, blue: 0.322),
                onPrimaryText: .black,
                onPositiveText: .black,
                onSecondaryAccentText: .black,
                colorScheme: .dark
            )
        case .daylightDesk:
            ThemePalette(
                background: Color(red: 0.957, green: 0.965, blue: 0.980),
                surface: Color(red: 1.000, green: 1.000, blue: 1.000),
                surfaceElevated: Color(red: 0.918, green: 0.929, blue: 0.953),
                border: Color(red: 0.824, green: 0.847, blue: 0.894),
                primary: Color(red: 0.310, green: 0.275, blue: 0.898),
                primaryBright: Color(red: 0.263, green: 0.220, blue: 0.792),
                positive: Color(red: 0.020, green: 0.588, blue: 0.412),
                secondaryAccent: Color(red: 0.486, green: 0.227, blue: 0.929),
                destructive: Color(red: 0.863, green: 0.149, blue: 0.149),
                textPrimary: Color(red: 0.067, green: 0.094, blue: 0.153),
                textSecondary: Color(red: 0.361, green: 0.404, blue: 0.482),
                textMuted: Color(red: 0.580, green: 0.624, blue: 0.698),
                onPrimaryText: .white,
                onPositiveText: .white,
                onSecondaryAccentText: .white,
                colorScheme: .light
            )
        }
    }

    var previewSwatches: [Color] {
        [palette.background, palette.primary, palette.positive, palette.secondaryAccent]
    }
}

/// Manages the active theme selection and persists it across launches.
@MainActor
@Observable
final class ThemeManager {
    private static let themeKey = "com.idlergame.selectedTheme.v1"

    var selectedTheme: AppTheme {
        didSet {
            userDefaults.set(selectedTheme.rawValue, forKey: Self.themeKey)
        }
    }

    var palette: ThemePalette {
        selectedTheme.palette
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        if let rawValue = userDefaults.string(forKey: Self.themeKey),
           let stored = AppTheme(rawValue: rawValue) {
            self.selectedTheme = stored
        } else {
            self.selectedTheme = .bloomberg
        }
    }
}

private struct ThemedCardModifier: ViewModifier {
    @Environment(ThemeManager.self) private var themeManager
    let cornerRadius: CGFloat
    let borderColor: Color?

    func body(content: Content) -> some View {
        let palette = themeManager.palette
        content
            .background(
                palette.surface,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(borderColor ?? palette.border, lineWidth: 1)
            )
    }
}

extension View {
    /// Applies the active theme's card surface and hairline border.
    func themedCard(cornerRadius: CGFloat = 12, borderColor: Color? = nil) -> some View {
        modifier(ThemedCardModifier(cornerRadius: cornerRadius, borderColor: borderColor))
    }
}
