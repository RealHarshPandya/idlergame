import Foundation

/// Formats large idle-game numbers and durations into compact, readable strings.
enum IdleNumberFormatter {
    private static let suffixes = [
        "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"
    ]

    /// Formats a numeric value using short scale suffixes (e.g., `1.25K`, `3.40M`).
    /// - Parameters:
    ///   - value: The value to format.
    ///   - showDecimalsUnderThousand: Whether values under 1,000 display decimal places.
    static func format(_ value: Double, showDecimalsUnderThousand: Bool = false) -> String {
        guard value.isFinite else {
            return "∞"
        }

        let isNegative = value < 0
        let magnitude = abs(value)
        let prefix = isNegative ? "-" : ""

        if magnitude < 1_000 {
            if showDecimalsUnderThousand {
                return "\(prefix)\(String(format: "%.1f", magnitude))"
            } else {
                return "\(prefix)\(Int(magnitude.rounded(.towardZero)))"
            }
        }

        let tier = Int(floor(log10(magnitude) / 3.0))
        if tier < suffixes.count {
            let scaled = magnitude / pow(1_000.0, Double(tier))
            return "\(prefix)\(String(format: "%.2f", scaled))\(suffixes[tier])"
        }

        return "\(prefix)\(String(format: "%.2e", magnitude))"
    }

    /// Formats a production rate (e.g., `12.5/s`, `1.42K/s`).
    static func formatRate(_ value: Double) -> String {
        "\(format(value, showDecimalsUnderThousand: true))/s"
    }

    /// Formats an elapsed time interval into a compact human-readable duration.
    static func formatDuration(_ seconds: TimeInterval) -> String {
        let clamped = max(0, Int(seconds.rounded(.towardZero)))
        let hours = clamped / 3_600
        let minutes = (clamped % 3_600) / 60
        let remainingSeconds = clamped % 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else if minutes > 0 {
            return "\(minutes)m \(remainingSeconds)s"
        } else {
            return "\(remainingSeconds)s"
        }
    }
}
