//
//  L10n.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

enum L10n {
    static func text(_ key: String.LocalizationValue) -> String {
        String(localized: key)
    }
}
