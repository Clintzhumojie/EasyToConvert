//
//  ConversionItem.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct ConversionItem: Identifiable {
    let id = UUID()
    let sourceURL: URL
    var status: ConversionStatus = .waiting
    var progress: Double = 0
}


