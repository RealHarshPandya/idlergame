import SwiftUI

/// Displays unlocked and in-progress gameplay achievements.
struct AchievementsView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    let engine: GameEngine

    private var palette: ThemePalette {
        themeManager.palette
    }

    private var completionFraction: Double {
        guard !engine.achievements.isEmpty else { return 0 }
        return Double(engine.unlockedAchievementCount) / Double(engine.achievements.count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    summaryCard

                    Text("Milestones")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(palette.primary)
                        .padding(.top, 4)

                    LazyVStack(spacing: 10) {
                        ForEach(engine.achievements) { achievement in
                            achievementRow(for: achievement)
                        }
                    }

                    lifetimeStatisticsCard
                }
                .padding()
            }
            .background(palette.background)
            .navigationTitle("Achievements")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(palette.primary)
                }
            }
        }
        .frame(minWidth: 360, minHeight: 460)
        .tint(palette.primary)
        .preferredColorScheme(palette.colorScheme)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Milestone Progress", systemImage: "trophy.fill")
                    .font(.headline)
                    .foregroundStyle(palette.primary)

                Spacer()

                Text("\(engine.unlockedAchievementCount) / \(engine.achievements.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.positive)
                    .monospacedDigit()
            }

            ProgressView(value: completionFraction)
                .tint(palette.positive)
        }
        .padding()
        .themedCard(cornerRadius: 12)
    }

    private var lifetimeStatisticsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Lifetime Statistics", systemImage: "chart.bar.fill")
                .font(.headline)
                .foregroundStyle(palette.primary)

            statRow(
                title: "Total Taps",
                value: engine.totalTaps.formatted(),
                iconName: "hand.tap.fill",
                iconColor: palette.primary
            )
            statRow(
                title: "Power-Ups Purchased",
                value: engine.lifetimePowerUpPurchases.formatted(),
                iconName: "arrow.up.circle.fill",
                iconColor: palette.secondaryAccent
            )
            statRow(
                title: "Generators Purchased",
                value: engine.lifetimeGeneratorsPurchased.formatted(),
                iconName: "gearshape.2.fill",
                iconColor: palette.secondaryAccent
            )
            statRow(
                title: "\(GameEngine.currencyName) Earned",
                value: IdleNumberFormatter.format(engine.lifetimeCurrencyEarned),
                iconName: GameEngine.currencyIcon,
                iconColor: palette.positive
            )
            statRow(
                title: "\(GameEngine.currencyName) Spent",
                value: IdleNumberFormatter.format(engine.lifetimeCurrencySpent),
                iconName: "cart.fill",
                iconColor: palette.primaryBright
            )
            statRow(
                title: "Prestiges Completed",
                value: engine.prestigeCount.formatted(),
                iconName: "sparkles",
                iconColor: palette.secondaryAccent
            )
            statRow(
                title: "Seconds Wasted",
                value: formattedSecondsWasted,
                iconName: "clock.fill",
                iconColor: palette.textSecondary
            )
        }
        .padding()
        .themedCard(cornerRadius: 12)
    }

    private var formattedSecondsWasted: String {
        let totalSeconds = Int(engine.lifetimeSecondsWasted.rounded(.towardZero))
        if totalSeconds < 60 {
            return "\(totalSeconds)s"
        }
        return "\(totalSeconds.formatted())s (\(IdleNumberFormatter.formatDuration(engine.lifetimeSecondsWasted)))"
    }

    private func statRow(
        title: String,
        value: String,
        iconName: String,
        iconColor: Color
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: iconName)
                .font(.subheadline)
                .foregroundStyle(iconColor)
                .frame(width: 20)

            Text(title)
                .foregroundStyle(palette.textSecondary)

            Spacer()

            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(palette.textPrimary)
                .monospacedDigit()
        }
        .font(.subheadline)
    }

    private func achievementRow(for achievement: Achievement) -> some View {
        let isUnlocked = engine.isAchievementUnlocked(achievement)
        let progress = engine.achievementProgress(for: achievement)
        let progressText = engine.achievementProgressText(for: achievement)
        let accent = isUnlocked ? palette.positive : palette.primary

        return HStack(spacing: 12) {
            Image(systemName: achievement.iconName)
                .font(.title3)
                .foregroundStyle(isUnlocked ? palette.positive : palette.textSecondary)
                .frame(width: 40, height: 40)
                .background(
                    (isUnlocked ? palette.positive : palette.surfaceElevated).opacity(isUnlocked ? 0.16 : 1.0),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(achievement.title)
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)

                    Spacer()

                    if isUnlocked {
                        Label("Unlocked", systemImage: "checkmark.seal.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(palette.positive)
                    }
                }

                Text(achievement.description)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)

                ProgressView(value: progress)
                    .tint(accent)

                Text(progressText)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(isUnlocked ? palette.positive : palette.textMuted)
                    .monospacedDigit()
            }
        }
        .padding(12)
        .themedCard(
            cornerRadius: 12,
            borderColor: isUnlocked ? palette.positive.opacity(0.45) : palette.border
        )
    }
}

#Preview {
    AchievementsView(engine: GameEngine())
        .environment(ThemeManager())
}
