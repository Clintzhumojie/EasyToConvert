//
//  ConversionOptions.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/14.
//

import Foundation

struct ConversionOptions {
    // 0 到 1 1表示质量最高
    var qulity: Double
    var compression: CompressionSetting
    var crop: CropRect? = nil
    var icoSize: IcoSize = .standard
}
