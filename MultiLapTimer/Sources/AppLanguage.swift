import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case simplified = "zh-Hans"
    case traditional = "zh-Hant"
    case english = "en"

    var id: String { rawValue }

    var nativeName: String {
        switch self {
        case .simplified: return "简体中文"
        case .traditional: return "繁體中文"
        case .english: return "English"
        }
    }

    static var systemDefault: AppLanguage {
        guard let preferred = Locale.preferredLanguages.first else {
            return .simplified
        }
        if preferred.hasPrefix("zh-Hant")
            || preferred.hasPrefix("zh-TW")
            || preferred.hasPrefix("zh-HK")
            || preferred.hasPrefix("zh-MO") {
            return .traditional
        }
        if preferred.hasPrefix("zh") {
            return .simplified
        }
        if preferred.hasPrefix("en") {
            return .english
        }
        return .simplified
    }
}
