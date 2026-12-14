import SwiftUI

/// Displays the player's current balance, production rate, and active prestige bonus.
struct HeaderView: View {
    @Environment(ThemeManager.self) private var themeManager

    let engine: GameEngine
    var onMenuTap: (() -> Void)? = nil

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: GameEngine.currencyIcon)
                        .font(.title2)
                        .foregroundStyle(palette.primaryBright)

                    Text(IdleNumberFormatter.format(engine.currency))
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .foregroundStyle(palette.primaryBright)
                        .monospacedDigit()
                        .contentTransition(.numericText())

                    Text(GameEngine.currencyName)
                        .font(.headline)
                        .foregroundStyle(palette.textSecondary)
                }

                HStack(spacing: 16) {
                    Label(
                        IdleNumberFormatter.formatRate(engine.productionPerSecond),
                        systemImage: "bolt.fill"
                    )
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(palette.positive)
                    .monospacedDigit()

                    Label(
                        "+\(IdleNumberFormatter.format(engine.clickPower, showDecimalsUnderThousand: true)) / tap",
                        systemImage: "hand.tap.fill"
                    )
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(palette.primary)
                    .monospacedDigit()

                    if engine.prestigePoints > 0 {
                        Label(
                            String(format: "%.2fx", engine.prestigeMultiplier),
                            systemImage: "star.fill"
                        )
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.secondaryAccent)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()

            if let onMenuTap {
                Button(action: onMenuTap) {
                    Image(systemName: "house.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.textSecondary)
                        .padding(8)
                        .background(
                            palette.surfaceElevated,
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Main Menu")
                .padding(10)
            }
        }
        .themedCard(cornerRadius: 12)
    }
}

#Preview {
    HeaderView(engine: GameEngine(), onMenuTap: {})
        .padding()
        .background(AppTheme.bloomberg.palette.background)
        .environment(ThemeManager())
}
