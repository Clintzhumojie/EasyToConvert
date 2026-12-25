//
//  ConversionStep.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/24.
//

import Foundation

enum ConversionToolID: String {
    case magick
//    case ffmpeg
}

enum ConversionStepOutput {
    case target
    case format(String)
    var rawValue: String? {
        switch self {
        case .target:
            "target"
        case .format(let value):
            value
        }
    }
}

struct ConversionStepTemplate {
    let tool: ConversionToolID
    let output: ConversionStepOutput
}

struct ConversionStep {
    let tool: ConversionToolID
    let outputExtension: String
}

struct ConversionRouteRule {
    let sources: Set<String>
    let targets: Set<String>
    let steps: [ConversionStepTemplate]
}
