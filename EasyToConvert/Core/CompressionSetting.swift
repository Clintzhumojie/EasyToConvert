//
//  CompressionSetting.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import Foundation

struct CompressionSetting {
    var strength: Double
    var isCustomized: Bool
    static let unchanged = CompressionSetting(strength: 0, isCustomized: false)
}
