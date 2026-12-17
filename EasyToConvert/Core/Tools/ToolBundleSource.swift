//
//  ToolBundleSource.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation

struct ToolBundleSource {
    let manifestURL: URL?
    let fallbackBaseURL: URL?
    let defaultBundle: String
    
    static let current = ToolBundleSource(
        manifestURL: nil,
        fallbackBaseURL: URL(string: "https://github.com/ImageMagick/ImageMagick/releases/download"),
        defaultBundle: "7.1.2-38"
    )
    
}


