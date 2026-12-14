import SwiftUI

/// Modal screen allowing the player to preview and select the active visual theme.
struct ThemeSelectorView: View {
    @Environment(ThemeManager.self) private var themeManager
    @Environment(\.dismiss) private var dismiss

    private var palette: ThemePalette {
        themeManager.palette
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Select a color theme for the terminal and game interface.")
                        .font(.subheadline)
                        .foregroundStyle(palette.textSecondary)

                    ForEach(AppTheme.allCases) { theme in
                        themeRow(for: theme)
                    }
                }
                .padding()
            }
            .background(palette.background)
            .navigationTitle("Theme Selector")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(palette.primary)
                }
            }
        }
        .frame(minWidth: 360, minHeight: 460)
        .tint(palette.primary)
        .preferredColorScheme(palette.colorScheme)
    }

    private func themeRow(for theme: AppTheme) -> some View {
        let isSelected = themeManager.selectedTheme == theme

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                themeManager.selectedTheme = theme
            }
        } label: {
            HStack(spacing: 14) {
                HStack(spacing: 5) {
                    ForEach(Array(theme.previewSwatches.enumerated()), id: \.offset) { _, color in
                        Circle()
                            .fill(color)
                            .frame(width: 18, height: 18)
                            .overlay(
                                Circle()
                                    .strokeBorder(palette.border, lineWidth: 1)
                            )
                    }
                }
                .padding(8)
                .background(
                    palette.surfaceElevated,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(theme.displayName)
                        .font(.headline)
                        .foregroundStyle(palette.textPrimary)

                    Text(theme.subtitle)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(palette.positive)
                } else {
                    Image(systemName: "circle")
                        .font(.title3)
                        .foregroundStyle(palette.textMuted)
                }
            }
            .padding(14)
            .themedCard(
                cornerRadius: 12,
                borderColor: isSelected ? palette.primary : palette.border
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ThemeSelectorView()
        .environment(ThemeManager())
}
