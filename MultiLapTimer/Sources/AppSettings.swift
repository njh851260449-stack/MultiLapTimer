import Foundation
import Combine

enum TimeFont: String, CaseIterable, Identifiable {
    case seven = "seven"
    case mono = "mono"
    case rounded = "rounded"

    var id: String { rawValue }

    func label(_ language: AppLanguage) -> String {
        switch self {
        case .seven: return L10n.t("font_seven", language)
        case .mono: return L10n.t("font_mono", language)
        case .rounded: return L10n.t("font_round", language)
        }
    }
}

final class AppSettings: ObservableObject {
    private enum Keys {
        static let language = "ios.language"
        static let title = "ios.customTitle"
        static let timeFont = "ios.timeFont"
        static let fontScale = "ios.fontScale"
        static let buttonScale = "ios.buttonScale"
    }

    @Published var language: AppLanguage {
        didSet { save() }
    }

    @Published var customTitle: String {
        didSet { save() }
    }

    @Published var timeFont: TimeFont {
        didSet { save() }
    }

    @Published var fontScale: Double {
        didSet { save() }
    }

    @Published var buttonScale: Double {
        didSet { save() }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let stored = defaults.string(forKey: Keys.language),
           let parsed = AppLanguage(rawValue: stored) {
            language = parsed
        } else {
            language = AppLanguage.systemDefault
        }

        customTitle = defaults.string(forKey: Keys.title) ?? ""

        if let stored = defaults.string(forKey: Keys.timeFont),
           let parsed = TimeFont(rawValue: stored) {
            timeFont = parsed
        } else {
            timeFont = .seven
        }

        let storedFont = (defaults.object(forKey: Keys.fontScale) as? NSNumber)?.doubleValue ?? 1.0
        fontScale = min(max(storedFont, 0.8), 1.3)

        let storedButton = (defaults.object(forKey: Keys.buttonScale) as? NSNumber)?.doubleValue ?? 1.0
        buttonScale = min(max(storedButton, 0.8), 1.3)
    }

    var headerTitle: String {
        let trimmed = customTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? L10n.t("header_title", language) : trimmed
    }

    func resetDisplayDefaults() {
        customTitle = ""
        timeFont = .seven
        fontScale = 1.0
        buttonScale = 1.0
    }

    private func save() {
        defaults.set(language.rawValue, forKey: Keys.language)
        defaults.set(customTitle, forKey: Keys.title)
        defaults.set(timeFont.rawValue, forKey: Keys.timeFont)
        defaults.set(fontScale, forKey: Keys.fontScale)
        defaults.set(buttonScale, forKey: Keys.buttonScale)
    }
}
