import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(ThemeManager.self) private var themeManager

    let engine: GameEngine

    @State private var isShowingMainMenu = true

    private var palette: ThemePalette {
        themeManager.palette
    }

    private var affordableUpgradeCount: Int {
        engine.upgrades.count { !$0.isPurchased && engine.canAfford($0.cost) }
    }

    private var isOfflineAlertPresented: Binding<Bool> {
        Binding(
            get: { !isShowingMainMenu && engine.offlineProgressSummary != nil },
            set: { isPresented in
                if !isPresented {
                    engine.dismissOfflineProgress()
                }
            }
        )
    }

    var body: some View {
        Group {
            if isShowingMainMenu {
                MainMenuView(
                    engine: engine,
                    onContinueGame: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isShowingMainMenu = false
                        }
                    },
                    onStartNewGame: {
                        engine.startNewGame()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isShowingMainMenu = false
                        }
                    }
                )
            } else {
                activeGameView
            }
        }
        .frame(minWidth: 360, minHeight: 540)
        .background(palette.background)
        .tint(palette.primary)
        .preferredColorScheme(palette.colorScheme)
        .onChange(of: scenePhase) { oldPhase, newPhase in
            guard !isShowingMainMenu else { return }

            switch newPhase {
            case .background, .inactive:
                engine.handleBackgrounded()
            case .active:
                if oldPhase != .active {
                    engine.handleReturnedToForeground()
                }
            @unknown default:
                break
            }
        }
        .alert(
            "Welcome Back!",
            isPresented: isOfflineAlertPresented,
            presenting: engine.offlineProgressSummary
        ) { _ in
            Button("Collect") {
                engine.dismissOfflineProgress()
            }
        } message: { summary in
            Text(
                "While you were away for \(IdleNumberFormatter.formatDuration(summary.elapsedSeconds)), your generators produced \(IdleNumberFormatter.format(summary.earnedCurrency)) \(GameEngine.currencyName)."
            )
        }
    }

    private var activeGameView: some View {
        VStack(spacing: 0) {
            HeaderView(engine: engine) {
                if engine.hasProgress || engine.hasSavedGame {
                    engine.save()
                }
                withAnimation(.easeInOut(duration: 0.2)) {
                    isShowingMainMenu = true
                }
            }
            .padding([.horizontal, .top])

            TabView {
                Tab("Produce", systemImage: "bolt.fill") {
                    GeneratorsView(engine: engine)
                }

                Tab("Upgrades", systemImage: "arrow.up.circle.fill") {
                    UpgradesView(engine: engine)
                }
                .badge(affordableUpgradeCount)

                Tab("Prestige", systemImage: "sparkles") {
                    PrestigeView(engine: engine)
                }
            }
        }
        .task {
            await engine.runGameLoop()
        }
    }
}

#Preview {
    ContentView(engine: GameEngine())
        .environment(ThemeManager())
}
