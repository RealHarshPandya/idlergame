import Foundation

/// A purchasable producer that generates currency passively each second.
struct Generator: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let name: String
    let subtitle: String
    let iconName: String
    let baseCost: Double
    let costGrowthFactor: Double
    let baseProductionPerSecond: Double
    var count: Int

    /// Calculates the cumulative cost to purchase `quantity` additional units of this generator.
    func cost(forQuantity quantity: Int = 1) -> Double {
        guard quantity > 0 else { return 0 }

        let firstUnitCost = baseCost * pow(costGrowthFactor, Double(count))
        if quantity == 1 || costGrowthFactor == 1.0 {
            return firstUnitCost * Double(quantity)
        }

        // Sum of geometric series: a * (r^n - 1) / (r - 1)
        let multiplier = (pow(costGrowthFactor, Double(quantity)) - 1.0) / (costGrowthFactor - 1.0)
        return firstUnitCost * multiplier
    }

    /// The cost of purchasing the next single unit.
    var nextCost: Double {
        cost(forQuantity: 1)
    }

    /// Base production per second from all owned units before multipliers.
    var baseTotalProduction: Double {
        baseProductionPerSecond * Double(count)
    }
}

/// Defines the gameplay effect applied when an upgrade is purchased.
enum UpgradeEffect: Hashable, Codable, Sendable {
    case clickMultiplier(Double)
    case generatorMultiplier(generatorID: String, multiplier: Double)
    case globalMultiplier(Double)
}

/// A one-time purchase that boosts tap power, a specific generator, or global output.
struct Upgrade: Identifiable, Hashable, Codable, Sendable {
    let id: String
    let name: String
    let description: String
    let iconName: String
    let cost: Double
    let effect: UpgradeEffect
    var isPurchased: Bool = false
}

/// Bulk-buy presets for generator purchases.
enum BuyQuantity: Int, CaseIterable, Identifiable, Sendable {
    case one = 1
    case ten = 10
    case twentyFive = 25

    var id: Int { rawValue }

    var label: String {
        "\(rawValue)x"
    }
}

/// Summary of currency earned while the app was closed or backgrounded.
struct OfflineProgress: Identifiable, Equatable, Sendable {
    let id = UUID()
    let elapsedSeconds: TimeInterval
    let earnedCurrency: Double
}

/// Defines how an achievement's unlock condition and progress are evaluated.
enum AchievementRequirement: Hashable, Sendable {
    case totalTaps(Int)
    case totalGenerators(Int)
    case purchasedUpgrades(Int)
    case lifetimeCurrency(Double)
    case prestigeCount(Int)
}

/// Milestone tracked by the game engine and displayed in the Achievements screen.
struct Achievement: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let requirement: AchievementRequirement
}

/// Codable snapshot persisted between app launches.
struct GameSaveData: Codable, Sendable {
    var currency: Double
    var runCurrencyEarned: Double
    var lifetimeCurrencyEarned: Double
    var lifetimeCurrencySpent: Double
    var totalTaps: Int
    var lifetimePowerUpPurchases: Int
    var lifetimeGeneratorsPurchased: Int
    var lifetimeSecondsWasted: TimeInterval
    var prestigeCount: Int
    var prestigePoints: Double
    var generatorCounts: [String: Int]
    var purchasedUpgradeIDs: Set<String>
    var unlockedAchievementIDs: Set<String>
    var lastSavedDate: Date

    init(
        currency: Double,
        runCurrencyEarned: Double,
        lifetimeCurrencyEarned: Double,
        lifetimeCurrencySpent: Double = 0,
        totalTaps: Int,
        lifetimePowerUpPurchases: Int = 0,
        lifetimeGeneratorsPurchased: Int = 0,
        lifetimeSecondsWasted: TimeInterval = 0,
        prestigeCount: Int,
        prestigePoints: Double,
        generatorCounts: [String: Int],
        purchasedUpgradeIDs: Set<String>,
        unlockedAchievementIDs: Set<String> = [],
        lastSavedDate: Date
    ) {
        self.currency = currency
        self.runCurrencyEarned = runCurrencyEarned
        self.lifetimeCurrencyEarned = lifetimeCurrencyEarned
        self.lifetimeCurrencySpent = lifetimeCurrencySpent
        self.totalTaps = totalTaps
        self.lifetimePowerUpPurchases = lifetimePowerUpPurchases
        self.lifetimeGeneratorsPurchased = lifetimeGeneratorsPurchased
        self.lifetimeSecondsWasted = lifetimeSecondsWasted
        self.prestigeCount = prestigeCount
        self.prestigePoints = prestigePoints
        self.generatorCounts = generatorCounts
        self.purchasedUpgradeIDs = purchasedUpgradeIDs
        self.unlockedAchievementIDs = unlockedAchievementIDs
        self.lastSavedDate = lastSavedDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        currency = try container.decode(Double.self, forKey: .currency)
        runCurrencyEarned = try container.decode(Double.self, forKey: .runCurrencyEarned)
        lifetimeCurrencyEarned = try container.decode(Double.self, forKey: .lifetimeCurrencyEarned)
        lifetimeCurrencySpent = try container.decodeIfPresent(Double.self, forKey: .lifetimeCurrencySpent) ?? 0
        totalTaps = try container.decode(Int.self, forKey: .totalTaps)
        lifetimePowerUpPurchases = try container.decodeIfPresent(Int.self, forKey: .lifetimePowerUpPurchases) ?? 0
        lifetimeGeneratorsPurchased = try container.decodeIfPresent(Int.self, forKey: .lifetimeGeneratorsPurchased) ?? 0
        lifetimeSecondsWasted = try container.decodeIfPresent(TimeInterval.self, forKey: .lifetimeSecondsWasted) ?? 0
        prestigeCount = try container.decode(Int.self, forKey: .prestigeCount)
        prestigePoints = try container.decode(Double.self, forKey: .prestigePoints)
        generatorCounts = try container.decode([String: Int].self, forKey: .generatorCounts)
        purchasedUpgradeIDs = try container.decode(Set<String>.self, forKey: .purchasedUpgradeIDs)
        unlockedAchievementIDs = try container.decodeIfPresent(Set<String>.self, forKey: .unlockedAchievementIDs) ?? []
        lastSavedDate = try container.decode(Date.self, forKey: .lastSavedDate)
    }
}
