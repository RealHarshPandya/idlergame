import Foundation
import Observation

struct Generator: Identifiable, Hashable {
    let id: String
    let name: String
    let symbol: String
    let baseCost: Double
    let perSecond: Double

    static let costGrowth = 1.15

    static let catalog: [Generator] = [
        Generator(id: "press", name: "Coin Press", symbol: "dollarsign.circle.fill", baseCost: 15, perSecond: 0.2),
        Generator(id: "ledger", name: "Bookkeeping", symbol: "book.closed.fill", baseCost: 120, perSecond: 1.2),
        Generator(id: "mint", name: "Mini Mint", symbol: "building.columns.fill", baseCost: 1_100, perSecond: 7),
        Generator(id: "exchange", name: "Exchange", symbol: "arrow.left.arrow.right.circle.fill", baseCost: 12_000, perSecond: 45),
        Generator(id: "vault", name: "Vault", symbol: "lock.shield.fill", baseCost: 130_000, perSecond: 260),
    ]

    var rateText: String { perSecond.rateText }
}

@Observable
final class GameModel {
    static let tickInterval: TimeInterval = 0.2

    private static let saveKey = "IdlerSave.v1"
    private static let maxOfflineSeconds: TimeInterval = 8 * 60 * 60
    private static let saveEvery: TimeInterval = 10

    var coins: Double = 0
    var totalEarned: Double = 0
    var taps: Int = 0
    var owned: [String: Int] = [:]
    var offlineEarnings: Double = 0

    private(set) var lastSaved = Date.now

    let generators = Generator.catalog

    init() {
        load()
        creditOfflineTime()
    }

    var perSecond: Double {
        generators.reduce(0) { total, generator in
            total + Double(owned[generator.id] ?? 0) * generator.perSecond
        }
    }

    var perTap: Double {
        max(1, perSecond * 0.05)
    }

    var units: Int {
        owned.values.reduce(0, +)
    }

    func cost(of generator: Generator) -> Double {
        generator.baseCost * pow(Generator.costGrowth, Double(owned[generator.id] ?? 0))
    }

    func canAfford(_ generator: Generator) -> Bool {
        coins >= cost(of: generator)
    }

    func tap() {
        coins += perTap
        totalEarned += perTap
        taps += 1
    }

    func buy(_ generator: Generator) {
        let price = cost(of: generator)
        guard coins >= price else { return }
        coins -= price
        owned[generator.id, default: 0] += 1
        save()
    }

    func tick() {
        let earned = perSecond * Self.tickInterval
        guard earned > 0 else { return }
        coins += earned
        totalEarned += earned
        if Date.now.timeIntervalSince(lastSaved) >= Self.saveEvery {
            save()
        }
    }

    func dismissOfflineEarnings() {
        offlineEarnings = 0
    }

    func reset() {
        coins = 0
        totalEarned = 0
        taps = 0
        owned = [:]
        offlineEarnings = 0
        save()
    }

    private func creditOfflineTime() {
        let elapsed = min(Date.now.timeIntervalSince(lastSaved), Self.maxOfflineSeconds)
        guard elapsed > 5, perSecond > 0 else { return }
        let earned = perSecond * elapsed
        coins += earned
        totalEarned += earned
        offlineEarnings = earned
    }

    func save() {
        let snapshot = Snapshot(
            coins: coins,
            totalEarned: totalEarned,
            taps: taps,
            owned: owned,
            lastSaved: .now
        )
        lastSaved = snapshot.lastSaved
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: Self.saveKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: Self.saveKey),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        coins = snapshot.coins
        totalEarned = snapshot.totalEarned
        taps = snapshot.taps
        owned = snapshot.owned
        lastSaved = snapshot.lastSaved
    }

    private struct Snapshot: Codable {
        var coins: Double
        var totalEarned: Double
        var taps: Int
        var owned: [String: Int]
        var lastSaved: Date
    }
}

extension Double {
    var coinText: String {
        let suffixes: [(threshold: Double, suffix: String)] = [
            (1e15, "Q"), (1e12, "T"), (1e9, "B"), (1e6, "M"), (1e3, "K"),
        ]
        for (threshold, suffix) in suffixes where self >= threshold {
            let scaled = self / threshold
            let digits = scaled >= 100 ? 0 : 1
            return scaled.formatted(.number.precision(.fractionLength(digits))) + suffix
        }
        return formatted(.number.precision(.fractionLength(0)))
    }

    var rateText: String {
        if self == 0 { return "0" }
        if self < 10 { return formatted(.number.precision(.fractionLength(1))) }
        return coinText
    }
}
