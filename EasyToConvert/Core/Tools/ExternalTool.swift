//
//  ExternalTool.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation

struct ToolDownload: Decodable, Sendable {
    let architecture: String
    let asset: String
    let sha256: String
    let url: URL?
    
    init(architecture: String, asset: String, sha256: String, url: URL? = nil) {
        self.architecture = architecture
        self.asset = asset
        self.sha256 = sha256
        self.url = url
    }
}

struct ExternalTool: Decodable, Identifiable, Sendable {
    let id: String
    let displayName: String
    let verifyArguments: [String]
    let expectedOutput: String
    let candidatePaths: [String]
    let managedExecutableRelativePath: String
    let downloads: [ToolDownload]
}
