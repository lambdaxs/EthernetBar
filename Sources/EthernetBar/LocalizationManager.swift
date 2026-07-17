import Combine
import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case simplifiedChinese = "zh-Hans"
    case english = "en"
    case french = "fr"
    case russian = "ru"
    case japanese = "ja"
    case korean = "ko"

    var id: String { rawValue }

    var nativeName: String {
        switch self {
        case .simplifiedChinese: "简体中文"
        case .english: "English"
        case .french: "Français"
        case .russian: "Русский"
        case .japanese: "日本語"
        case .korean: "한국어"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    static func systemDefault() -> AppLanguage {
        for preferred in Locale.preferredLanguages {
            if preferred.hasPrefix("zh") { return .simplifiedChinese }
            if preferred.hasPrefix("fr") { return .french }
            if preferred.hasPrefix("ru") { return .russian }
            if preferred.hasPrefix("ja") { return .japanese }
            if preferred.hasPrefix("ko") { return .korean }
            if preferred.hasPrefix("en") { return .english }
        }
        return .english
    }
}

@MainActor
final class LocalizationManager: ObservableObject {
    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: Self.languageKey) }
    }

    private static let languageKey = "appLanguage"

    init() {
        if let stored = UserDefaults.standard.string(forKey: Self.languageKey),
           let language = AppLanguage(rawValue: stored) {
            self.language = language
        } else {
            self.language = AppLanguage.systemDefault()
        }
    }

    func text(_ key: String) -> String {
        localizedBundle.localizedString(forKey: key, value: key, table: nil)
    }

    func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: language.locale, arguments: arguments)
    }

    private var localizedBundle: Bundle {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return .main
        }
        return bundle
    }
}
