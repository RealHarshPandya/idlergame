import SwiftUI

struct ContentView: View {
    @State private var game = GameModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    if game.offlineEarnings > 0 {
                        offlineCard
                    }
                    balance
                    tapPad
                    shop
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Idler")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset", role: .destructive) { game.reset() }
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(GameModel.tickInterval))
                game.tick()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                game.save()
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: game.taps)
        .sensoryFeedback(.increase, trigger: game.units)
    }

    private var offlineCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "moon.zzz.fill")
                .font(.title3)
                .foregroundStyle(Color.accentColor)
            VStack(alignment: .leading, spacing: 2) {
                Text("While you were away")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("+\(game.offlineEarnings.coinText) coins")
                    .font(.subheadline.weight(.semibold))
            }
            Spacer()
            Button {
                withAnimation(.snappy) { game.dismissOfflineEarnings() }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
    }

    private var balance: some View {
        VStack(spacing: 8) {
            Text(game.coins.coinText)
                .font(.system(size: 52, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text("\(game.perSecond.rateText) coins per second")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var tapPad: some View {
        Button {
            withAnimation(.snappy(duration: 0.18)) {
                game.tap()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.16))
                Circle()
                    .strokeBorder(Color.accentColor.opacity(0.35), lineWidth: 2)
                VStack(spacing: 10) {
                    Image(systemName: "hand.tap.fill")
                        .font(.system(size: 40, weight: .semibold))
                    Text("+\(game.perTap.coinText)")
                        .font(.headline.monospacedDigit())
                }
                .foregroundStyle(Color.accentColor)
            }
            .frame(width: 210, height: 210)
            .contentShape(.circle)
        }
        .buttonStyle(PressableScale())
        .accessibilityLabel("Earn coins")
        .accessibilityHint("Tapping adds \(game.perTap.coinText) coins")
    }

    private var shop: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Generators")
                    .font(.title3.bold())
                Spacer()
                Text("\(game.units) owned")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 10) {
                ForEach(game.generators) { generator in
                    GeneratorRow(
                        generator: generator,
                        cost: game.cost(of: generator),
                        count: game.owned[generator.id] ?? 0,
                        canAfford: game.canAfford(generator)
                    ) {
                        withAnimation(.snappy) { game.buy(generator) }
                    }
                }
            }
        }
    }
}

private struct GeneratorRow: View {
    let generator: Generator
    let cost: Double
    let count: Int
    let canAfford: Bool
    let buy: () -> Void

    var body: some View {
        Button(action: buy) {
            HStack(spacing: 14) {
                Image(systemName: generator.symbol)
                    .font(.title3)
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 42, height: 42)
                    .background(Color.accentColor.opacity(0.14), in: .circle)

                VStack(alignment: .leading, spacing: 3) {
                    Text(generator.name)
                        .font(.subheadline.weight(.semibold))
                    Text("\(generator.rateText) coins per second each")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 3) {
                    Text(cost.coinText)
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(canAfford ? .primary : .secondary)
                    Text(count == 0 ? "Buy" : "\(count) owned")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .disabled(!canAfford)
        .opacity(canAfford ? 1 : 0.55)
        .accessibilityLabel("\(generator.name), \(cost.coinText) coins, \(count) owned")
    }
}

private struct PressableScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.snappy(duration: 0.18), value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
}
