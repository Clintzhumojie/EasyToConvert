//
//  ConversionStatus.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation
enum ConversionStatus {
    case waiting
    case converting
    case succeeded(URL)
    case failed(String)
}
