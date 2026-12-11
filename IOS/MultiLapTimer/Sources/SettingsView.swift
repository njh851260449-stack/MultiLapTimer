import SwiftUI
import Foundation

struct SettingsView: View {
    @ObservedObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var font: TimeFont
    @State private var fontScale: Double
    @State private var buttonScale: Double

    init(settings: AppSettings) {
        self.settings = settings
        _title = State(initialValue: settings.customTitle)
        _font = State(initialValue: settings.timeFont)
        _fontScale = State(initialValue: settings.fontScale)
        _buttonScale = State(initialValue: settings.buttonScale)
    }

    private var language: AppLanguage { settings.language }

    var body: some View {
        ZStack {
            Theme.screenGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        sectionLabel(L10n.t("app_title_label", language))
                        TextField(L10n.t("app_title_hint", language), text: $title)
                            .font(.system(size: 15))
                            .foregroundStyle(Theme.text)
                            .textInputAutocapitalization(.sentences)
                            .padding(.horizontal, 13)
                            .frame(height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(hex: "#070C10")!)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(Theme.border, lineWidth: 1)
                                    )
                            )
                            .onChange(of: title) { value in
                                if value.count > 24 {
                                    title = String(value.prefix(24))
                                }
                            }

                        sectionLabel(L10n.t("time_font_label", language))
                            .padding(.top, 2)
                        fontPicker

                        HStack {
                            sectionLabel(L10n.t("font_size_label", language))
                            Spacer()
                            Text(percent(fontScale))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Theme.cyan)
                        }
                        Slider(value: $fontScale, in: 0.8...1.3, step: 0.05)
                            .tint(Theme.cyan)

                        HStack {
                            sectionLabel(L10n.t("button_size_label", language))
                            Spacer()
                            Text(percent(buttonScale))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Theme.cyan)
                        }
                        Slider(value: $buttonScale, in: 0.8...1.3, step: 0.05)
                            .tint(Theme.cyan)

                        sectionLabel(L10n.t("color_preview", language))
                            .padding(.top, 2)
                        TimeDisplayView(
                            text: "00:12:34.567",
                            color: Theme.cyan,
                            font: font,
                            height: CGFloat(min(132, max(48, 62.0 * fontScale)))
                        )
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(hex: "#070C10")!)
                        )

                        Button {
                            title = ""
                            font = .seven
                            fontScale = 1.0
                            buttonScale = 1.0
                        } label: {
                            Text(L10n.t("reset_defaults", language))
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(Theme.textSoft)
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(Theme.border, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 2)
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
                        settings.customTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        settings.timeFont = font
                        settings.fontScale = fontScale
                        settings.buttonScale = buttonScale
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
                Text(L10n.t("settings_title", language))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text(L10n.t("settings_subtitle", language))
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
        .padding(.bottom, 12)
    }

    private var fontPicker: some View {
        HStack(spacing: 7) {
            ForEach(TimeFont.allCases) { option in
                Button {
                    font = option
                } label: {
                    Text(option.label(language))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(font == option ? Theme.cyan : Theme.textSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                        .frame(height: 40)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(font == option ? Theme.cyan.opacity(0.09) : Color(hex: "#0E171E")!)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(font == option ? Theme.cyan.opacity(0.65) : Theme.border, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: .medium))
            .tracking(0.4)
            .foregroundStyle(Theme.muted)
    }

    private func percent(_ value: Double) -> String {
        L10n.f("percent_format", language, Int((value * 100).rounded()))
    }
}
