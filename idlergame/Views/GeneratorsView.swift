import SwiftUI

/// Displays the tap area and the list of purchasable passive generators.
struct GeneratorsView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Bindable var engine: GameEngine

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                TapAreaView(engine: engine)

                HStack {
                    Text("Generators")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(palette.primary)

                    Spacer()

                    Picker("Buy Quantity", selection: $engine.selectedBuyQuantity) {
                        ForEach(BuyQuantity.allCases) { quantity in
                            Text(quantity.label).tag(quantity)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(palette.primary)
                    .frame(maxWidth: 180)
                }

                LazyVStack(spacing: 10) {
                    ForEach(engine.generators) { generator in
                        GeneratorRowView(
                            generator: generator,
                            productionPerSecond: engine.productionPerSecond(for: generator),
                            buyQuantity: engine.selectedBuyQuantity.rawValue,
                            currency: engine.currency
                        ) {
                            engine.buyGenerator(id: generator.id)
                        }
                    }
                }
            }
            .padding()
        }
        .background(palette.background)
    }
}

/// Row representing a single generator type and its bulk-buy action.
private struct GeneratorRowView: View {
    @Environment(ThemeManager.self) private var themeManager

    let generator: Generator
    let productionPerSecond: Double
    let buyQuantity: Int
    let currency: Double
    let onBuy: () -> Void

    private var palette: ThemePalette {
        themeManager.palette
    }

    private var cost: Double {
        generator.cost(forQuantity: buyQuantity)
    }

    private var canAfford: Bool {
        currency >= cost
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: generator.iconName)
                .font(.title2)
                .foregroundStyle(palette.primary)
                .frame(width: 40, height: 40)
                .background(
                    palette.primary.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(generator.name)
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)

                    Text("x\(generator.count)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(generator.count > 0 ? palette.primaryBright : palette.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(palette.surfaceElevated, in: Capsule())
                        .monospacedDigit()
                }

                Text(generator.subtitle)
                    .font(.caption)
                    .foregroundStyle(palette.textSecondary)
                    .lineLimit(1)

                Text(
                    generator.count > 0
                        ? "Producing \(IdleNumberFormatter.formatRate(productionPerSecond))"
                        : "Base: \(IdleNumberFormatter.formatRate(generator.baseProductionPerSecond)) each"
                )
                .font(.caption2.weight(.medium))
                .foregroundStyle(generator.count > 0 ? palette.positive : palette.textSecondary)
                .monospacedDigit()
            }

            Spacer()

            Button(action: onBuy) {
                VStack(spacing: 2) {
                    Text("Buy \(buyQuantity)x")
                        .font(.caption.weight(.semibold))
                    Text(IdleNumberFormatter.format(cost))
                        .font(.caption2)
                        .monospacedDigit()
                }
                .foregroundStyle(canAfford ? palette.onPositiveText : palette.textMuted)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .tint(canAfford ? palette.positive : palette.surfaceElevated)
            .disabled(!canAfford)
        }
        .padding(12)
        .themedCard(cornerRadius: 12)
    }
}

#Preview {
    GeneratorsView(engine: GameEngine())
        .environment(ThemeManager())
}
