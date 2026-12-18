//
//  MagickCompressionArguments.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import Foundation

enum MagickCompressionArguments {
    static func make(for setting: CompressionSetting, outputExtension: String) -> [String] {
        guard setting.isCustomized else {
            return []
        }
        
        let strength = min(max(setting.strength,0), 1)
        let percent = strength * 100
        let ext = outputExtension.lowercased()
        
        switch ext {
        case "gif":
            return []
        case "png":
            let level = Int((percent / 100 * 9).rounded())
            return ["-quality", String(level * 10 + 5)]
        case "webp" where strength == 0:
            return ["-lossless", "1", "-quality", "100"]
        case "avif":
            let quality = Int((100 - percent).rounded())
            return ["-quality", String(max(1, quality))]
        default:
            let quality = Int((100 - percent / 100 * 99).rounded())
            return ["-quality", String(quality)]
        }
    }
}
