import SwiftUI

/// Lists available and purchased one-time upgrades.
struct UpgradesView: View {
    @Environment(ThemeManager.self) private var themeManager

    let engine: GameEngine

    private var palette: ThemePalette {
        themeManager.palette
    }

    private var availableUpgrades: [Upgrade] {
        engine.upgrades.filter { !$0.isPurchased }
    }

    private var purchasedUpgrades: [Upgrade] {
        engine.upgrades.filter(\.isPurchased)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if availableUpgrades.isEmpty {
                    ContentUnavailableView(
                        "All Upgrades Purchased",
                        systemImage: "checkmark.seal.fill",
                        description: Text("You have unlocked every upgrade for this run.")
                    )
                    .padding(.vertical, 24)
                } else {
                    Text("Available")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(palette.primary)

                    LazyVStack(spacing: 10) {
                        ForEach(availableUpgrades) { upgrade in
                            UpgradeRowView(
                                upgrade: upgrade,
                                canAfford: engine.canAfford(upgrade.cost)
                            ) {
                                engine.buyUpgrade(id: upgrade.id)
                            }
                        }
                    }
                }

                if !purchasedUpgrades.isEmpty {
                    Text("Owned")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(palette.primary)
                        .padding(.top, 4)

                    LazyVStack(spacing: 10) {
                        ForEach(purchasedUpgrades) { upgrade in
                            UpgradeRowView(upgrade: upgrade, canAfford: false, onBuy: {})
                        }
                    }
                }
            }
            .padding()
        }
        .background(palette.background)
    }
}

private struct UpgradeRowView: View {
    @Environment(ThemeManager.self) private var themeManager

    let upgrade: Upgrade
    let canAfford: Bool
    let onBuy: () -> Void

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: upgrade.iconName)
                .font(.title3)
                .foregroundStyle(upgrade.isPurchased ? palette.positive : palette.primary)
                .frame(width: 40, height: 40)
                .background(
                    (upgrade.isPurchased ? palette.positive : palette.primary).opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(upgrade.name)
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)

                Text(upgrade.description)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
            }

            Spacer()

            if upgrade.isPurchased {
                Label("Owned", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(palette.positive)
            } else {
                Button(action: onBuy) {
                    Text(IdleNumberFormatter.format(upgrade.cost))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(canAfford ? palette.onPositiveText : palette.textMuted)
                        .monospacedDigit()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(canAfford ? palette.positive : palette.surfaceElevated)
                .disabled(!canAfford)
            }
        }
        .padding(12)
        .themedCard(cornerRadius: 12)
    }
}

#Preview {
    UpgradesView(engine: GameEngine())
        .environment(ThemeManager())
}
