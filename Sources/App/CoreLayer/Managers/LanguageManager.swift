import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case japanese = "ja"
    case russian = "ru"
    case arabic = "ar"
    case indonesian = "id"
    case turkish = "tr"
    case vietnamese = "vi"
    case hindi = "hi"
    case italian = "it"
    case polish = "pl"
    case armenian = "hy"
    case greek = "el"
    case kazakh = "kk"
    case kyrgyz = "ky"
    case portuguese = "pt"
    case romanian = "ro"
    case ukrainian = "uk"
    case uzbek = "uz"

    var displayName: String {
        switch self {
        case .english:
            return Loc.ChangeLanguage.english
        case .spanish:
            return Loc.ChangeLanguage.spanish
        case .french:
            return Loc.ChangeLanguage.french
        case .german:
            return Loc.ChangeLanguage.german
        case .japanese:
            return Loc.ChangeLanguage.japanese
        case .russian:
            return Loc.ChangeLanguage.russian
        case .arabic:
            return Loc.ChangeLanguage.arabic
        case .indonesian:
            return Loc.ChangeLanguage.indonesian
        case .turkish:
            return Loc.ChangeLanguage.turkish
        case .vietnamese:
            return Loc.ChangeLanguage.vietnamese
        case .hindi:
            return Loc.ChangeLanguage.hindi
        case .italian:
            return Loc.ChangeLanguage.italian
        case .polish:
            return Loc.ChangeLanguage.polish
        case .armenian:
            return Loc.ChangeLanguage.armenian
        case .greek:
            return Loc.ChangeLanguage.greek
        case .kazakh:
            return Loc.ChangeLanguage.kazakh
        case .kyrgyz:
            return Loc.ChangeLanguage.kyrgyz
        case .portuguese:
            return Loc.ChangeLanguage.portuguese
        case .romanian:
            return Loc.ChangeLanguage.romanian
        case .ukrainian:
            return Loc.ChangeLanguage.ukrainian
        case .uzbek:
            return Loc.ChangeLanguage.uzbek
        }
    }

    var locale: Locale {
        return Locale(identifier: rawValue)
    }

    var flagISOCode: String {
        switch self {
        case .english: return "us"
        case .spanish: return "es"
        case .french: return "fr"
        case .german: return "de"
        case .japanese: return "jp"
        case .russian: return "ru"
        case .arabic: return "sa"
        case .indonesian: return "id"
        case .turkish: return "tr"
        case .vietnamese: return "vn"
        case .hindi: return "in"
        case .italian: return "it"
        case .polish: return "pl"
        case .armenian: return "am"
        case .greek: return "gr"
        case .kazakh: return "kz"
        case .kyrgyz: return "kg"
        case .portuguese: return "pt"
        case .romanian: return "ro"
        case .ukrainian: return "ua"
        case .uzbek: return "uz"
        }
    }

    var nativeDisplayName: String {
        switch self {
        case .english:
            return "English"
        case .spanish:
            return "Español"
        case .french:
            return "Français"
        case .german:
            return "Deutsch"
        case .japanese:
            return "日本語"
        case .russian:
            return "Русский"
        case .arabic:
            return "العربية"
        case .indonesian:
            return "Bahasa Indonesia"
        case .turkish:
            return "Türkçe"
        case .vietnamese:
            return "Tiếng Việt"
        case .hindi:
            return "हिन्दी"
        case .italian:
            return "Italiano"
        case .polish:
            return "Polski"
        case .armenian:
            return "Հայերեն"
        case .greek:
            return "Ελληνικά"
        case .kazakh:
            return "Қазақша"
        case .kyrgyz:
            return "Кыргызча"
        case .portuguese:
            return "Português"
        case .romanian:
            return "Română"
        case .ukrainian:
            return "Українська"
        case .uzbek:
            return "Oʻzbekcha"
        }
    }
}

final class LanguageManager: ObservableObject {
    static let shared = LanguageManager()

    private let languageKey = "AppleLanguages"
    private let hasSetLanguageKey = "HasSetLanguageManually"

    @Published private(set) var currentLanguage: AppLanguage

    private init() {
        // Check if user has manually set a language before
        let hasSetManually = UserDefaults.standard.bool(forKey: hasSetLanguageKey)

        // Try to get saved language from AppleLanguages
        if hasSetManually,
           let savedLanguages = UserDefaults.standard.stringArray(forKey: languageKey),
           let firstLanguage = savedLanguages.first,
           let savedLanguage = AppLanguage(rawValue: String(firstLanguage.prefix(2))) {
            self.currentLanguage = savedLanguage
            print("🌍 LanguageManager: Loaded saved language: \(savedLanguage.rawValue)")
        } else {
            // Auto-detect system language on first launch
            self.currentLanguage = LanguageManager.detectSystemLanguage()
            print("🌍 LanguageManager: Auto-detected language: \(currentLanguage.rawValue)")
        }
    }

    func setLanguage(_ language: AppLanguage) -> Bool {
        guard language != currentLanguage else { return false }

        // Save the selected language
        UserDefaults.standard.set([language.rawValue], forKey: languageKey)
        UserDefaults.standard.set(true, forKey: hasSetLanguageKey)
        UserDefaults.standard.synchronize()

        print("🌍 LanguageManager: Saved language preference: \(language.rawValue)")
        print("🌍 LanguageManager: AppleLanguages = \(UserDefaults.standard.stringArray(forKey: languageKey) ?? [])")

        currentLanguage = language

        // Return true to indicate that a restart is needed
        return true
    }

    static func detectSystemLanguage() -> AppLanguage {
        let systemLanguages = Locale.preferredLanguages

        for systemLang in systemLanguages {
            let languageCode = String(systemLang.prefix(2))

            if let appLanguage = AppLanguage(rawValue: languageCode) {
                return appLanguage
            }
        }

        // Default to English if no match found
        return .english
    }
}
