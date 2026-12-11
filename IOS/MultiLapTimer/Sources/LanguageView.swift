import SwiftUI

struct LanguageView: View {
    @ObservedObject var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    private var language: AppLanguage { settings.language }

    var body: some View {
        ZStack {
            Theme.screenGradient.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(L10n.t("language_title", language))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Theme.text)
                        Text(L10n.t("language_subtitle", language))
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
                .padding(.bottom, 16)

                VStack(spacing: 8) {
                    ForEach(AppLanguage.allCases) { option in
                        Button {
                            settings.language = option
                            dismiss()
                        } label: {
                            HStack {
                                Text(option.nativeName)
                                    .font(.system(size: 16.5, weight: .medium))
                                    .foregroundStyle(option == language ? Theme.cyan : Theme.text)
                                Spacer()
                                if option == language {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(Theme.cyan)
                                }
                            }
                            .padding(.horizontal, 15)
                            .frame(height: 56)
                            .background(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .fill(option == language ? Theme.cyan.opacity(0.09) : Color(hex: "#0E171E")!)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(
                                        option == language ? Theme.cyan.opacity(0.65) : Theme.border,
                                        lineWidth: 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 20)

                Button {
                    dismiss()
                } label: {
                    Text(L10n.t("close", language))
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
                .padding(.horizontal, 20)
                .padding(.bottom, 18)
            }
        }
    }
}
