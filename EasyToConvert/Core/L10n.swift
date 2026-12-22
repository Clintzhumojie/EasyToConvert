//
//  L10n.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

enum L10n {
    static var locate = Locale.autoupdatingCurrent

    static func text(_ key: String.LocalizationValue) -> String {
        String(localized: key, bundle: localizationBundle, locale: locate)
    }

    private static var localizationBundle: Bundle {
        let identifier = locate.identifier.replacingOccurrences(of: "_", with: "-")
        if identifier.hasPrefix("zh-Hans") || identifier.hasPrefix("zh-CN") {
            return bundle(named: "zh-Hans") ?? .main
        }
        if identifier.hasPrefix("zh-Hant") || identifier.hasPrefix("zh-TW") || identifier.hasPrefix("zh-HK") {
            return bundle(named: "zh-Hant") ?? bundle(named: "en") ?? .main
        }
        if let bundle = bundle(named: identifier) {
            return bundle
        }
        if let code = locate.language.languageCode?.identifier, let bundle = bundle(named: code) {
            return bundle
        }
        return bundle(named: "en") ?? .main
    }

    private static func bundle(named name: String) -> Bundle? {
        guard let path = Bundle.main.path(forResource: name, ofType: "lproj") else {
            return nil
        }
        return Bundle(path: path)
    }
}
