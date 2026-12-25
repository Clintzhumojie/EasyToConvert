//
//  FormatExtension.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/24.
//

import Foundation

enum FormatExtension {
    static func normalized(_ ext: String) -> String {
        let value = ext.lowercased()
        return value == "jpeg" ? "jpg" : value
    }
}
