import Foundation
import Observation

/// Central state container and simulation engine for the idle game.
/// Uses Swift's `@Observable` macro and structured concurrency instead of Combine.
@MainActor
@Observable
final class GameEngine {
    // MARK: - Configuration

    static let currencyName = "Sparks"
    static let currencyIcon = "sparkles"
    static let prestigePointName = "Astral Shards"
    static let prestigeBonusPerPoint = 0.25
    static let prestigeThreshold = 10_000.0
    static let offlineEfficiency = 0.50
    static let maxOfflineSeconds: TimeInterval = 8 * 3_600
    static let minimumOfflineBannerSeconds: TimeInterval = 10

    private static let saveKey = "com.idlergame.saveData.v1"

    // MARK: - Observable State

    private(set) var currency: Double = 0
    private(set) var runCurrencyEarned: Double = 0
    private(set) var lifetimeCurrencyEarned: Double = 0
    private(set) var lifetimeCurrencySpent: Double = 0
    private(set) var totalTaps: Int = 0
    private(set) var lifetimePowerUpPurchases: Int = 0
    private(set) var lifetimeGeneratorsPurchased: Int = 0
    private(set) var lifetimeSecondsWasted: TimeInterval = 0
    private(set) var prestigeCount: Int = 0
    private(set) var prestigePoints: Double = 0
    private(set) var generators: [Generator]
    private(set) var upgrades: [Upgrade]
    private(set) var unlockedAchievementIDs: Set<String> = []
    private(set) var hasSavedGame: Bool = false

    let achievements: [Achievement] = GameEngine.defaultAchievements()

    var selectedBuyQuantity: BuyQuantity = .one
    var offlineProgressSummary: OfflineProgress?

    // MARK: - Private Timing State

    private let userDefaults: UserDefaults
    private var lastTickDate: Date = .now
    private var lastAutoSaveDate: Date = .now

    // MARK: - Initialization

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.generators = Self.defaultGenerators()
        self.upgrades = Self.defaultUpgrades()
        load()
    }

    // MARK: - Derived Multipliers & Rates

    var prestigeMultiplier: Double {
        1.0 + (prestigePoints * Self.prestigeBonusPerPoint)
    }

    var globalMultiplier: Double {
        let upgradeMultiplier = upgrades
            .filter(\.isPurchased)
            .reduce(1.0) { partial, upgrade in
                if case .globalMultiplier(let multiplier) = upgrade.effect {
                    return partial * multiplier
                }
                return partial
            }
        return upgradeMultiplier * prestigeMultiplier
    }

    var clickPower: Double {
        let clickMultiplier = upgrades
            .filter(\.isPurchased)
            .reduce(1.0) { partial, upgrade in
                if case .clickMultiplier(let multiplier) = upgrade.effect {
                    return partial * multiplier
                }
                return partial
            }
        return 1.0 * clickMultiplier * globalMultiplier
    }

    var productionPerSecond: Double {
        generators.reduce(0) { partial, generator in
            partial + productionPerSecond(for: generator)
        }
    }

    var pendingPrestigePoints: Double {
        let totalPotential = floor(sqrt(lifetimeCurrencyEarned / Self.prestigeThreshold))
        return max(0, totalPotential - prestigePoints)
    }

    var canPrestige: Bool {
        pendingPrestigePoints >= 1
    }

    var totalGeneratorCount: Int {
        generators.reduce(0) { $0 + $1.count }
    }

    var purchasedUpgradeCount: Int {
        upgrades.count(where: \.isPurchased)
    }

    var unlockedAchievementCount: Int {
        unlockedAchievementIDs.count
    }

    var hasProgress: Bool {
        lifetimeCurrencyEarned > 0
            || totalTaps > 0
            || prestigeCount > 0
            || totalGeneratorCount > 0
            || lifetimeSecondsWasted > 0
    }

    func isAchievementUnlocked(_ achievement: Achievement) -> Bool {
        unlockedAchievementIDs.contains(achievement.id)
    }

    /// Returns normalized completion progress in `0...1` for a given achievement.
    func achievementProgress(for achievement: Achievement) -> Double {
        if isAchievementUnlocked(achievement) {
            return 1.0
        }

        switch achievement.requirement {
        case .totalTaps(let target):
            return min(1.0, Double(totalTaps) / Double(max(1, target)))
        case .totalGenerators(let target):
            return min(1.0, Double(totalGeneratorCount) / Double(max(1, target)))
        case .purchasedUpgrades(let target):
            return min(1.0, Double(purchasedUpgradeCount) / Double(max(1, target)))
        case .lifetimeCurrency(let target):
            return min(1.0, lifetimeCurrencyEarned / max(1.0, target))
        case .prestigeCount(let target):
            return min(1.0, Double(prestigeCount) / Double(max(1, target)))
        }
    }

    /// Formats current progress against the target requirement for display.
    func achievementProgressText(for achievement: Achievement) -> String {
        switch achievement.requirement {
        case .totalTaps(let target):
            let current = isAchievementUnlocked(achievement) ? target : min(totalTaps, target)
            return "\(current) / \(target) taps"
        case .totalGenerators(let target):
            let current = isAchievementUnlocked(achievement) ? target : min(totalGeneratorCount, target)
            return "\(current) / \(target) generators"
        case .purchasedUpgrades(let target):
            let current = isAchievementUnlocked(achievement) ? target : min(purchasedUpgradeCount, target)
            return "\(current) / \(target) upgrades"
        case .lifetimeCurrency(let target):
            let current = isAchievementUnlocked(achievement) ? target : min(lifetimeCurrencyEarned, target)
            return "\(IdleNumberFormatter.format(current)) / \(IdleNumberFormatter.format(target)) \(Self.currencyName)"
        case .prestigeCount(let target):
            let current = isAchievementUnlocked(achievement) ? target : min(prestigeCount, target)
            return "\(current) / \(target) prestiges"
        }
    }

    func productionPerSecond(for generator: Generator) -> Double {
        let specificMultiplier = upgrades
            .filter(\.isPurchased)
            .reduce(1.0) { partial, upgrade in
                if case .generatorMultiplier(let targetID, let multiplier) = upgrade.effect,
                   targetID == generator.id {
                    return partial * multiplier
                }
                return partial
            }
        return generator.baseTotalProduction * specificMultiplier * globalMultiplier
    }

    // MARK: - Player Actions

    func tap() {
        earn(clickPower)
        totalTaps += 1
        evaluateAchievements()
    }

    func canAfford(_ amount: Double) -> Bool {
        currency >= amount
    }

    func buyGenerator(id: String, quantity: Int? = nil) {
        let buyAmount = quantity ?? selectedBuyQuantity.rawValue
        guard let index = generators.firstIndex(where: { $0.id == id }) else {
            return
        }

        let cost = generators[index].cost(forQuantity: buyAmount)
        guard currency >= cost else {
            return
        }

        currency -= cost
        lifetimeCurrencySpent += cost
        generators[index].count += buyAmount
        lifetimeGeneratorsPurchased += buyAmount
        evaluateAchievements()
        save()
    }

    func buyUpgrade(id: String) {
        guard let index = upgrades.firstIndex(where: { $0.id == id }),
              !upgrades[index].isPurchased else {
            return
        }

        let cost = upgrades[index].cost
        guard currency >= cost else {
            return
        }

        currency -= cost
        lifetimeCurrencySpent += cost
        lifetimePowerUpPurchases += 1
        upgrades[index].isPurchased = true
        evaluateAchievements()
        save()
    }

    func prestige() {
        let gainedPoints = pendingPrestigePoints
        guard gainedPoints >= 1 else {
            return
        }

        prestigePoints += gainedPoints
        prestigeCount += 1

        // Reset current run progress while retaining prestige bonuses and lifetime totals.
        currency = 0
        runCurrencyEarned = 0
        generators = Self.defaultGenerators()
        upgrades = Self.defaultUpgrades()
        evaluateAchievements()
        save()
    }

    func dismissOfflineProgress() {
        offlineProgressSummary = nil
    }

    func startNewGame() {
        resetAllProgress()
    }

    func resetAllProgress() {
        currency = 0
        runCurrencyEarned = 0
        lifetimeCurrencyEarned = 0
        lifetimeCurrencySpent = 0
        totalTaps = 0
        lifetimePowerUpPurchases = 0
        lifetimeGeneratorsPurchased = 0
        lifetimeSecondsWasted = 0
        prestigeCount = 0
        prestigePoints = 0
        generators = Self.defaultGenerators()
        upgrades = Self.defaultUpgrades()
        unlockedAchievementIDs = []
        offlineProgressSummary = nil
        hasSavedGame = false
        userDefaults.removeObject(forKey: Self.saveKey)
    }

    // MARK: - Simulation Loop

    /// Runs the 10 Hz simulation loop using Swift structured concurrency.
    func runGameLoop() async {
        lastTickDate = .now
        lastAutoSaveDate = .now

        while !Task.isCancelled {
            do {
                try await Task.sleep(for: .milliseconds(100))
            } catch {
                break
            }

            let now = Date.now
            let deltaTime = max(0, now.timeIntervalSince(lastTickDate))
            lastTickDate = now

            tick(deltaTime: deltaTime)

            if now.timeIntervalSince(lastAutoSaveDate) >= 5 {
                save()
                lastAutoSaveDate = now
            }
        }
    }

    /// Advances the simulation by `deltaTime` seconds.
    func tick(deltaTime: TimeInterval) {
        guard deltaTime > 0 else { return }
        lifetimeSecondsWasted += deltaTime
        let produced = productionPerSecond * deltaTime
        if produced > 0 {
            earn(produced)
        }
    }

    // MARK: - Lifecycle & Persistence

    func handleBackgrounded() {
        save()
    }

    func handleReturnedToForeground() {
        guard let data = userDefaults.data(forKey: Self.saveKey),
              let saved = try? JSONDecoder().decode(GameSaveData.self, from: data) else {
            lastTickDate = .now
            return
        }

        applyOfflineEarnings(since: saved.lastSavedDate)
        lastTickDate = .now
    }

    func save() {
        let generatorCounts = Dictionary(
            uniqueKeysWithValues: generators.map { ($0.id, $0.count) }
        )
        let purchasedUpgradeIDs = Set(
            upgrades.filter(\.isPurchased).map(\.id)
        )

        let payload = GameSaveData(
            currency: currency,
            runCurrencyEarned: runCurrencyEarned,
            lifetimeCurrencyEarned: lifetimeCurrencyEarned,
            lifetimeCurrencySpent: lifetimeCurrencySpent,
            totalTaps: totalTaps,
            lifetimePowerUpPurchases: lifetimePowerUpPurchases,
            lifetimeGeneratorsPurchased: lifetimeGeneratorsPurchased,
            lifetimeSecondsWasted: lifetimeSecondsWasted,
            prestigeCount: prestigeCount,
            prestigePoints: prestigePoints,
            generatorCounts: generatorCounts,
            purchasedUpgradeIDs: purchasedUpgradeIDs,
            unlockedAchievementIDs: unlockedAchievementIDs,
            lastSavedDate: .now
        )

        if let encoded = try? JSONEncoder().encode(payload) {
            userDefaults.set(encoded, forKey: Self.saveKey)
            hasSavedGame = true
        }
    }

    func load() {
        guard let data = userDefaults.data(forKey: Self.saveKey),
              let saved = try? JSONDecoder().decode(GameSaveData.self, from: data) else {
            hasSavedGame = false
            return
        }

        currency = saved.currency
        runCurrencyEarned = saved.runCurrencyEarned
        lifetimeCurrencyEarned = saved.lifetimeCurrencyEarned
        lifetimeCurrencySpent = saved.lifetimeCurrencySpent
        totalTaps = saved.totalTaps
        lifetimePowerUpPurchases = saved.lifetimePowerUpPurchases
        lifetimeGeneratorsPurchased = saved.lifetimeGeneratorsPurchased
        lifetimeSecondsWasted = saved.lifetimeSecondsWasted
        prestigeCount = saved.prestigeCount
        prestigePoints = saved.prestigePoints
        unlockedAchievementIDs = saved.unlockedAchievementIDs

        for index in generators.indices {
            let id = generators[index].id
            generators[index].count = saved.generatorCounts[id] ?? 0
        }

        for index in upgrades.indices {
            let id = upgrades[index].id
            upgrades[index].isPurchased = saved.purchasedUpgradeIDs.contains(id)
        }

        hasSavedGame = true
        evaluateAchievements()
        applyOfflineEarnings(since: saved.lastSavedDate)
    }

    // MARK: - Helpers

    private func earn(_ amount: Double) {
        guard amount > 0 else { return }
        currency += amount
        runCurrencyEarned += amount
        lifetimeCurrencyEarned += amount
        evaluateAchievements()
    }

    private func evaluateAchievements() {
        for achievement in achievements where !unlockedAchievementIDs.contains(achievement.id) {
            let isMet: Bool
            switch achievement.requirement {
            case .totalTaps(let target):
                isMet = totalTaps >= target
            case .totalGenerators(let target):
                isMet = totalGeneratorCount >= target
            case .purchasedUpgrades(let target):
                isMet = purchasedUpgradeCount >= target
            case .lifetimeCurrency(let target):
                isMet = lifetimeCurrencyEarned >= target
            case .prestigeCount(let target):
                isMet = prestigeCount >= target
            }

            if isMet {
                unlockedAchievementIDs.insert(achievement.id)
            }
        }
    }

    private func applyOfflineEarnings(since lastSavedDate: Date) {
        let rawElapsed = Date.now.timeIntervalSince(lastSavedDate)
        let clampedElapsed = min(max(0, rawElapsed), Self.maxOfflineSeconds)
        guard clampedElapsed >= Self.minimumOfflineBannerSeconds else {
            return
        }

        let earned = productionPerSecond * clampedElapsed * Self.offlineEfficiency
        guard earned > 0 else {
            return
        }

        earn(earned)
        offlineProgressSummary = OfflineProgress(
            elapsedSeconds: clampedElapsed,
            earnedCurrency: earned
        )
        save()
    }

    // MARK: - Default Content Catalog

    private static func defaultGenerators() -> [Generator] {
        [
            Generator(
                id: "collector",
                name: "Spark Collector",
                subtitle: "Gathers ambient energy automatically",
                iconName: "wand.and.stars",
                baseCost: 15,
                costGrowthFactor: 1.15,
                baseProductionPerSecond: 0.5,
                count: 0
            ),
            Generator(
                id: "prism",
                name: "Prism Array",
                subtitle: "Focuses light into steady output",
                iconName: "diamond.fill",
                baseCost: 100,
                costGrowthFactor: 1.15,
                baseProductionPerSecond: 4,
                count: 0
            ),
            Generator(
                id: "dynamo",
                name: "Flux Dynamo",
                subtitle: "Spins up kinetic energy reserves",
                iconName: "gearshape.2.fill",
                baseCost: 1_100,
                costGrowthFactor: 1.15,
                baseProductionPerSecond: 32,
                count: 0
            ),
            Generator(
                id: "reactor",
                name: "Core Reactor",
                subtitle: "Synthesizes high-density sparks",
                iconName: "atom",
                baseCost: 12_000,
                costGrowthFactor: 1.15,
                baseProductionPerSecond: 260,
                count: 0
            ),
            Generator(
                id: "observatory",
                name: "Starlight Relay",
                subtitle: "Channels cosmic energy from orbit",
                iconName: "star.circle.fill",
                baseCost: 130_000,
                costGrowthFactor: 1.15,
                baseProductionPerSecond: 1_800,
                count: 0
            )
        ]
    }

    private static func defaultUpgrades() -> [Upgrade] {
        [
            Upgrade(
                id: "reinforced_tap",
                name: "Focused Tap",
                description: "Doubles your tap power.",
                iconName: "hand.tap.fill",
                cost: 50,
                effect: .clickMultiplier(2)
            ),
            Upgrade(
                id: "polished_collectors",
                name: "Polished Lenses",
                description: "Spark Collectors produce 2x as much.",
                iconName: "wand.and.stars",
                cost: 250,
                effect: .generatorMultiplier(generatorID: "collector", multiplier: 2)
            ),
            Upgrade(
                id: "harmonic_tap",
                name: "Harmonic Resonance",
                description: "Triples your tap power.",
                iconName: "waveform.path.ecg",
                cost: 1_000,
                effect: .clickMultiplier(3)
            ),
            Upgrade(
                id: "prism_refraction",
                name: "Tri-Band Refraction",
                description: "Prism Arrays produce 2x as much.",
                iconName: "diamond.fill",
                cost: 2_500,
                effect: .generatorMultiplier(generatorID: "prism", multiplier: 2)
            ),
            Upgrade(
                id: "overdrive_grid",
                name: "Overdrive Grid",
                description: "Boosts all production by 50%.",
                iconName: "bolt.circle.fill",
                cost: 15_000,
                effect: .globalMultiplier(1.5)
            ),
            Upgrade(
                id: "quantum_conduit",
                name: "Quantum Conduit",
                description: "Doubles all production across every source.",
                iconName: "square.stack.3d.up.fill",
                cost: 100_000,
                effect: .globalMultiplier(2)
            )
        ]
    }

    private static func defaultAchievements() -> [Achievement] {
        [
            Achievement(
                id: "first_spark",
                title: "First Spark",
                description: "Tap manually to collect your first Spark.",
                iconName: "hand.tap.fill",
                requirement: .totalTaps(1)
            ),
            Achievement(
                id: "tap_100",
                title: "High Frequency Trader",
                description: "Reach 100 manual taps.",
                iconName: "bolt.horizontal.fill",
                requirement: .totalTaps(100)
            ),
            Achievement(
                id: "first_generator",
                title: "Automation Online",
                description: "Purchase your first passive generator.",
                iconName: "gearshape.fill",
                requirement: .totalGenerators(1)
            ),
            Achievement(
                id: "generators_25",
                title: "Industrial Desk",
                description: "Own 25 generators simultaneously.",
                iconName: "building.2.fill",
                requirement: .totalGenerators(25)
            ),
            Achievement(
                id: "generators_100",
                title: "Mega Grid",
                description: "Own 100 generators simultaneously.",
                iconName: "cpu.fill",
                requirement: .totalGenerators(100)
            ),
            Achievement(
                id: "first_upgrade",
                title: "System Optimization",
                description: "Purchase your first upgrade.",
                iconName: "arrow.up.circle.fill",
                requirement: .purchasedUpgrades(1)
            ),
            Achievement(
                id: "all_upgrades",
                title: "Full Allocation",
                description: "Purchase all 6 upgrades in a single run.",
                iconName: "checkmark.seal.fill",
                requirement: .purchasedUpgrades(6)
            ),
            Achievement(
                id: "lifetime_1k",
                title: "Kilowatt Club",
                description: "Earn 1,000 lifetime Sparks.",
                iconName: "chart.line.uptrend.xyaxis",
                requirement: .lifetimeCurrency(1_000)
            ),
            Achievement(
                id: "lifetime_100k",
                title: "Market Mover",
                description: "Earn 100,000 lifetime Sparks.",
                iconName: "crown.fill",
                requirement: .lifetimeCurrency(100_000)
            ),
            Achievement(
                id: "first_prestige",
                title: "Astral Ascension",
                description: "Complete your first Prestige reset.",
                iconName: "sparkles",
                requirement: .prestigeCount(1)
            )
        ]
    }
}
