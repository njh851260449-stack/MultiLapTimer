import SwiftUI
import Foundation

struct ColorPickerView: View {
    let stopwatch: Stopwatch
    @ObservedObject var settings: AppSettings
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var hex: String
    @State private var invalid = false

    private let presets = [
        "#00E5FF", "#3BE39A", "#FFB454", "#FF6172",
        "#FF5CE1", "#B388FF", "#5B8CFF", "#F2F7FA",
        "#C6FF00", "#FF8A3D", "#00FFC8", "#FFD600"
    ]

    init(stopwatch: Stopwatch, settings: AppSettings, onSave: @escaping (String) -> Void) {
        self.stopwatch = stopwatch
        self.settings = settings
        self.onSave = onSave
        _hex = State(initialValue: stopwatch.colorHex)
    }

    private var language: AppLanguage { settings.language }
    private var selectedColor: Color { Color(hex: hex) ?? Theme.cyan }

    var body: some View {
        ZStack {
            Theme.screenGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        sectionLabel(L10n.t("color_preview", language))
                        TimeDisplayView(
                            text: "00:12:34.567",
                            color: selectedColor,
                            font: settings.timeFont,
                            height: CGFloat(min(96, max(40, 50.0 * settings.fontScale)))
                        )
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(hex: "#070C10")!)
                        )

                        sectionLabel(L10n.t("color_presets", language))
                            .padding(.top, 2)

                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 6),
                            spacing: 8
                        ) {
                            ForEach(presets, id: \.self) { preset in
                                Button {
                                    hex = preset
                                    invalid = false
                                } label: {
                                    Circle()
                                        .fill(Color(hex: preset) ?? Theme.cyan)
                                        .frame(width: 36, height: 36)
                                        .overlay(
                                            Circle().stroke(
                                                isSelected(preset) ? Color.white : Color.white.opacity(0.20),
                                                lineWidth: isSelected(preset) ? 2.5 : 1
                                            )
                                        )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(preset)
                            }
                        }

                        sectionLabel(L10n.t("color_custom", language))
                            .padding(.top, 2)

                        TextField("#00E5FF", text: $hex)
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(Theme.text)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 13)
                            .frame(height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(hex: "#070C10")!)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(invalid ? Theme.red : Theme.border, lineWidth: 1)
                                    )
                            )
                            .onChange(of: hex) { _ in
                                invalid = false
                            }

                        if invalid {
                            Text(L10n.t("color_invalid", language))
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.red)
                        }
                    }
                    .padding(20)
                }

                HStack(spacing: 9) {
                    Button {
                        dismiss()
                    } label: {
                        Text(L10n.t("cancel", language))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.textSoft)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Theme.border, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)

                    Button {
                        let normalized = normalizedHex
                        guard Color(hex: normalized) != nil else {
                            invalid = true
                            return
                        }
                        onSave(normalized.uppercased())
                        dismiss()
                    } label: {
                        Text(L10n.t("save", language))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color(hex: "#032027")!)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Theme.cyan)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 16)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.t("color_title", language))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text(L10n.f("color_subtitle", language, stopwatch.displayName(language)))
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Theme.panel))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 14)
    }

    private var normalizedHex: String {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.hasPrefix("#") ? trimmed : "#\(trimmed)"
    }

    private func isSelected(_ value: String) -> Bool {
        normalizedHex.uppercased() == value.uppercased()
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .medium))
            .tracking(0.4)
            .foregroundStyle(Theme.muted)
    }
}
