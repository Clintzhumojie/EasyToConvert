//
//  CropRect.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/21.
//

import Foundation

struct CropRect: Equatable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double
}

enum CropAspect: String, CaseIterable, Identifiable {
    case free
    case square
    case fourThree
    case sixteenNine
    case threeTwo
    case twoThree
    case nineSixteen
    
    var id: String {rawValue}
    
    var ratio: Double? {
        switch self {
        case .free: return nil
        case .square: return 1
        case .fourThree: return 4.0 / 3.0
        case .sixteenNine: return 16.0/9.0
        case .threeTwo: return 3.0/2.0
        case .twoThree: return 2.0/3.0
        case .nineSixteen: return 9.0/16.0
        }
    }
    
    var title: String {
        switch self {
        case .free: return L10n.text("conversion.cropFree")
        case .square: return "1:1"
        case .fourThree: return "4:3"
        case .sixteenNine: return "16:9"
        case .threeTwo: return "3:2"
        case .twoThree: return "2:3"
        case .nineSixteen: return "9:16"
        }
    }
}

enum CropField {
    case width
    case height
    case x
    case y
}
