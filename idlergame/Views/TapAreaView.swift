import SwiftUI

/// Primary interactive button that lets the player generate currency manually.
struct TapAreaView: View {
    @Environment(ThemeManager.self) private var themeManager

    let engine: GameEngine

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        Button {
            engine.tap()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: GameEngine.currencyIcon)
                    .font(.system(size: 36, weight: .semibold))
                    .symbolEffect(.bounce, value: engine.totalTaps)

                Text("Collect \(GameEngine.currencyName)")
                    .font(.headline)

                Text("+\(IdleNumberFormatter.format(engine.clickPower, showDecimalsUnderThousand: true)) per tap")
                    .font(.caption)
                    .foregroundStyle(palette.onPrimaryText.opacity(0.78))
                    .monospacedDigit()
            }
            .foregroundStyle(palette.onPrimaryText)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 22)
            .background(
                LinearGradient(
                    colors: [palette.primaryBright, palette.primary],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(palette.primaryBright.opacity(0.6), lineWidth: 1)
            )
        }
        .buttonStyle(TapScaleButtonStyle())
        .sensoryFeedback(.impact(weight: .light), trigger: engine.totalTaps)
    }
}

/// Applies a tactile spring scale animation while pressed without blocking scroll or click events.
private struct TapScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    TapAreaView(engine: GameEngine())
        .padding()
        .background(AppTheme.bloomberg.palette.background)
        .environment(ThemeManager())
}
