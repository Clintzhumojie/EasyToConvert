//
//  ToolDownloadURL.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation

enum ToolDownloadURL {
    static func primary(manifestURL: URL, asset: String) -> URL {
        manifestURL.deletingLastPathComponent().appendingPathComponent(asset)
    }
    
    static func fallback(baseURL: URL, bundle: String, asset: String) -> URL {
        baseURL
            .appendingPathComponent(bundle)
            .appendingPathComponent(asset)
    }
}
