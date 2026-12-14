import SwiftUI

/// Entry menu offering Continue Game, New Game, Theme Selector, and Achievements.
struct MainMenuView: View {
    @Environment(ThemeManager.self) private var themeManager

    let engine: GameEngine
    let onContinueGame: () -> Void
    let onStartNewGame: () -> Void

    @State private var isShowingThemeSelector = false
    @State private var isShowingAchievements = false
    @State private var isShowingNewGameConfirmation = false

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                heroSection

                if engine.hasSavedGame {
                    savedSessionBanner
                }

                VStack(spacing: 12) {
                    continueGameButton
                    newGameButton
                    themeSelectorButton
                    achievementsButton
                }
            }
            .padding()
            .frame(maxWidth: 460)
            .frame(maxWidth: .infinity)
        }
        .background(palette.background)
        .sheet(isPresented: $isShowingThemeSelector) {
            ThemeSelectorView()
                .environment(themeManager)
        }
        .sheet(isPresented: $isShowingAchievements) {
            AchievementsView(engine: engine)
                .environment(themeManager)
        }
        .alert("Start New Game?", isPresented: $isShowingNewGameConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Start New Game", role: .destructive) {
                onStartNewGame()
            }
        } message: {
            Text(
                "This will erase your current saved \(GameEngine.currencyName), generators, upgrades, \(GameEngine.prestigePointName), and achievements."
            )
        }
    }

    private var heroSection: some View {
        VStack(spacing: 10) {
            Image(systemName: GameEngine.currencyIcon)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(palette.primaryBright)
                .frame(width: 80, height: 80)
                .background(
                    palette.primary.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(palette.primary.opacity(0.45), lineWidth: 1)
                )

            Text("SPARK TERMINAL")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(palette.primaryBright)
                .tracking(1.2)

            Text("IDLE PRODUCTION & PRESTIGE EXCHANGE")
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.textSecondary)
                .tracking(0.8)
        }
        .padding(.top, 12)
    }

    private var savedSessionBanner: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Saved Session")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(palette.textSecondary)

                Text("\(IdleNumberFormatter.format(engine.currency)) \(GameEngine.currencyName)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(palette.primaryBright)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(IdleNumberFormatter.formatRate(engine.productionPerSecond))
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(palette.positive)

                if engine.prestigePoints > 0 {
                    Text("\(IdleNumberFormatter.format(engine.prestigePoints)) \(GameEngine.prestigePointName)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(palette.secondaryAccent)
                }
            }
        }
        .padding(14)
        .themedCard(cornerRadius: 12)
    }

    private var continueGameButton: some View {
        Button {
            onContinueGame()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "play.fill")
                    .font(.title3)
                    .foregroundStyle(engine.hasSavedGame ? palette.onPositiveText : palette.textMuted)
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Continue Game")
                        .font(.headline)
                    Text(
                        engine.hasSavedGame
                            ? "Resume your active production run"
                            : "No saved game available"
                    )
                    .font(.caption)
                    .opacity(0.8)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(engine.hasSavedGame ? palette.onPositiveText : palette.textMuted)
            .padding(14)
            .background(
                engine.hasSavedGame ? palette.positive : palette.surfaceElevated,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        engine.hasSavedGame ? palette.positive.opacity(0.6) : palette.border,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(!engine.hasSavedGame)
    }

    private var newGameButton: some View {
        Button {
            if engine.hasSavedGame {
                isShowingNewGameConfirmation = true
            } else {
                onStartNewGame()
            }
        } label: {
            menuRowLabel(
                title: "New Game",
                subtitle: "Start a fresh production session",
                iconName: "plus.circle.fill",
                iconColor: palette.primary
            )
        }
        .buttonStyle(.plain)
    }

    private var themeSelectorButton: some View {
        Button {
            isShowingThemeSelector = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "paintpalette.fill")
                    .font(.title3)
                    .foregroundStyle(palette.primary)
                    .frame(width: 36, height: 36)
                    .background(
                        palette.primary.opacity(0.14),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Theme Selector")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)

                    Text(themeManager.selectedTheme.displayName)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                }

                Spacer()

                HStack(spacing: 4) {
                    ForEach(Array(themeManager.selectedTheme.previewSwatches.enumerated()), id: \.offset) { _, color in
                        Circle()
                            .fill(color)
                            .frame(width: 10, height: 10)
                            .overlay(
                                Circle()
                                    .strokeBorder(palette.border, lineWidth: 0.75)
                            )
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.textSecondary)
            }
            .padding(14)
            .themedCard(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }

    private var achievementsButton: some View {
        Button {
            isShowingAchievements = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "trophy.fill")
                    .font(.title3)
                    .foregroundStyle(palette.secondaryAccent)
                    .frame(width: 36, height: 36)
                    .background(
                        palette.secondaryAccent.opacity(0.14),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text("Achievements")
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)

                    Text("\(engine.unlockedAchievementCount) of \(engine.achievements.count) unlocked")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .monospacedDigit()
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.textSecondary)
            }
            .padding(14)
            .themedCard(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }

    private func menuRowLabel(
        title: String,
        subtitle: String,
        iconName: String,
        iconColor: Color
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: iconName)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 36, height: 36)
                .background(
                    iconColor.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.textSecondary)
        }
        .padding(14)
        .themedCard(cornerRadius: 12)
    }
}

#Preview {
    MainMenuView(
        engine: GameEngine(),
        onContinueGame: {},
        onStartNewGame: {}
    )
    .environment(ThemeManager())
}
