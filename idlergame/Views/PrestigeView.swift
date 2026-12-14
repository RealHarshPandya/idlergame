import SwiftUI

/// Displays prestige progression, lifetime stats, and reset controls.
struct PrestigeView: View {
    @Environment(ThemeManager.self) private var themeManager

    let engine: GameEngine

    @State private var isShowingPrestigeConfirmation = false
    @State private var isShowingResetConfirmation = false

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                prestigeSummaryCard
                statsCard
                resetCard
            }
            .padding()
        }
        .background(palette.background)
        .alert("Prestige Now?", isPresented: $isShowingPrestigeConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Prestige", role: .destructive) {
                engine.prestige()
            }
        } message: {
            Text(
                "Reset current \(GameEngine.currencyName), generators, and upgrades to claim \(IdleNumberFormatter.format(engine.pendingPrestigePoints)) \(GameEngine.prestigePointName)."
            )
        }
        .alert("Reset All Progress?", isPresented: $isShowingResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Erase Everything", role: .destructive) {
                engine.resetAllProgress()
            }
        } message: {
            Text("This permanently deletes your save data, including \(GameEngine.prestigePointName).")
        }
    }

    private var prestigeSummaryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Prestige", systemImage: "sparkles")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(palette.primary)
                Spacer()
                Text("\(IdleNumberFormatter.format(engine.prestigePoints)) \(GameEngine.prestigePointName)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.secondaryAccent)
            }

            Text(
                "Each \(GameEngine.prestigePointName.dropLast()) grants +\(Int(GameEngine.prestigeBonusPerPoint * 100))% production to all taps and generators."
            )
            .font(.subheadline)
            .foregroundStyle(palette.textSecondary)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Current Bonus")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    Text(String(format: "%.2fx", engine.prestigeMultiplier))
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(palette.textPrimary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Claimable on Prestige")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    Text("+\(IdleNumberFormatter.format(engine.pendingPrestigePoints))")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(engine.canPrestige ? palette.secondaryAccent : palette.textSecondary)
                }
            }

            Button {
                isShowingPrestigeConfirmation = true
            } label: {
                Text(
                    engine.canPrestige
                        ? "Prestige for +\(IdleNumberFormatter.format(engine.pendingPrestigePoints)) \(GameEngine.prestigePointName)"
                        : "Earn \(IdleNumberFormatter.format(GameEngine.prestigeThreshold)) lifetime \(GameEngine.currencyName) to unlock"
                )
                .foregroundStyle(engine.canPrestige ? palette.onSecondaryAccentText : palette.textMuted)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(engine.canPrestige ? palette.secondaryAccent : palette.surfaceElevated)
            .disabled(!engine.canPrestige)
        }
        .padding()
        .themedCard(cornerRadius: 12)
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Statistics")
                .font(.headline)
                .foregroundStyle(palette.primary)

            statRow(title: "Run \(GameEngine.currencyName) Earned", value: IdleNumberFormatter.format(engine.runCurrencyEarned))
            statRow(title: "Lifetime \(GameEngine.currencyName) Earned", value: IdleNumberFormatter.format(engine.lifetimeCurrencyEarned))
            statRow(title: "Total Taps", value: "\(engine.totalTaps)")
            statRow(title: "Prestiges Completed", value: "\(engine.prestigeCount)")
        }
        .padding()
        .themedCard(cornerRadius: 12)
    }

    private var resetCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Save Data")
                .font(.headline)
                .foregroundStyle(palette.primary)

            Button("Reset All Progress", role: .destructive) {
                isShowingResetConfirmation = true
            }
            .buttonStyle(.bordered)
            .tint(palette.destructive)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .themedCard(cornerRadius: 12)
    }

    private func statRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(palette.textSecondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundStyle(palette.textPrimary)
                .monospacedDigit()
        }
        .font(.subheadline)
    }
}

#Preview {
    PrestigeView(engine: GameEngine())
        .environment(ThemeManager())
}
