//
//  ToolPathStore.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import Foundation

struct ToolPathStore {
    private let key = "tool_paths"

    private static var fileURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EasyToConvert", isDirectory: true)
            .appendingPathComponent("settings.json")
    }

    func path(for toolID: String) -> URL? {
        guard let paths = load()[toolID] else { return nil }
        return URL(fileURLWithPath: paths)
    }

    func save(_ url: URL, for toolID: String) {
        let directory = Self.fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var json: [String: Any] = [:]
        if let data = try? Data(contentsOf: Self.fileURL),
           let saved = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            json = saved
        }
        var paths = json[key] as? [String: String] ?? [:]
        paths[toolID] = url.path
        json[key] = paths
        guard let data = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys]) else {
            return
        }
        try? data.write(to: Self.fileURL, options: .atomic)
    }
    
    func remove(for toolID: String) {
        guard let data = try? Data(contentsOf: Self.fileURL),
              var json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }
        var paths = json[key] as? [String: String] ?? [:]
        paths[toolID] = nil
        json[key] = paths
        guard let newData = try? JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys]) else {
            return
        }
        try? newData.write(to: Self.fileURL, options: .atomic)
    }

    private func load() -> [String: String] {
        guard let data = try? Data(contentsOf: Self.fileURL),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let paths = json[key] as? [String: String] else {
            return [:]
        }
        return paths
    }
}
