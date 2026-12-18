//
//  FormatRecommendation.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import Foundation

enum FormatRecommendation {
    static let imageOutputs = ["jpg", "png", "webp", "avif", "pdf", "tiff", "gif", "ico"]

    static func recommendedIDs(for sources: [URL], available: [String]) -> [String] {
        let inputs = Set(sources.map { normalized($0.pathExtension) })
        guard !inputs.isEmpty else { return [] }

        let preferred: [String]
        if inputs.count == 1, let only = inputs.first, let specific = specificOutputs[only] {
            preferred = specific
        } else {
            preferred = imageOutputs
        }

        let result = preferred.filter { available.contains($0) && !inputs.contains($0) }
        return Array(result.prefix(8))
    }
    
    static func inputKey(for sources: [URL]) -> String {
        Set(sources.map { normalized($0.pathExtension) }).sorted().joined(separator: ",")
    }

    private static let specificOutputs: [String: [String]] = [
        "jpg": ["webp", "png", "avif", "pdf", "tiff", "gif", "ico"],
        "gif": ["webp", "png", "jpg", "pdf"],
        "ico": ["png", "webp", "jpg", "tiff"]
    ]

    private static func normalized(_ ext: String) -> String {
        let value = ext.lowercased()
        return value == "jpeg" ? "jpg" : value
    }
}
