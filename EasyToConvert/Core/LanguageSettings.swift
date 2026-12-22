//
//  LanguageSettings.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import Foundation
import Observation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case english = "en"
    case german = "de"
    case spanish = "es"
    case portugueseBrazil = "pt-BR"
    case french = "fr"
    case italian = "it"
    case japanese = "ja"
    case korean = "ko"
    case traditionalChinese = "zh-Hant"
    case simplifiedChinese = "zh-Hans"
    
    var id: String {
        rawValue
    }
    
    var menuTitle: String {
        switch self {
        case .system: return L10n.text("settings.language.system")
        case .english: return "English"
        case .german: return "Deutsch"
        case .spanish: return "Español"
        case .portugueseBrazil: return "Português (Brasil)"
        case .french: return "Français"
        case .italian: return "Italiano"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .traditionalChinese: return "繁體中文"
        case .simplifiedChinese: return "简体中文"
        }
    }
    
    var locate: Locale {
        if self == .system {
            let preferred = Locale.preferredLanguages.first ?? "en"
            return Locale(identifier: preferred)
        }
        return Locale(identifier: id)
    }
}

@Observable
final class LanguageSettings {
    private static let key = "language_preference"
    private(set) var selection: AppLanguage
    
    init() {
        let saved = Self.loadPreference()
        selection = AppLanguage(rawValue: saved ?? "") ?? .system
        L10n.locate = selection.locate
    }
    
    func select(_ language: AppLanguage) {
        selection = language
        L10n.locate = language.locate
        Self.savePreference(language.rawValue)
    }
    
    private static var fileURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EasyToConvert", isDirectory: true)
            .appendingPathComponent("settings.json")
        
    }
    
    
    private static func loadPreference() -> String?  {
        guard let data = try? Data(contentsOf: fileURL),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json["language_preference"] as? String
    }
    
    private static func savePreference(_ value: String) {
        let directory = fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var json: [String: Any] = [:]
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            json = saved
        }
        json[key] = value
        guard let data = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys]) else {
            return
        }
        try? data.write(to: fileURL, options: .atomic)
    }
}
