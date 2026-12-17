//
//  ToolSetupStore.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation
struct ToolSetupStore {
    private let key = "tool_setup_completed_versions"
    
    private var fileURL: URL {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EasyToConvert", isDirectory: true)
        return directory.appendingPathComponent("settings.json")
    }
    
    func isRequired() -> Bool {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        guard let data = try? Data(contentsOf: fileURL),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let versions = json[key] as? [String] else {
            return true
        }
        return !versions.contains(version)
    }
    
    func rememberCompleted() throws {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var json: [String: Any] = [:]
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            json = saved
        }
        var versions = json[key] as? [String] ?? []
        if !versions.contains(version) {
            versions.append(version)
        }
        json[key] = versions
        let data = try JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: fileURL, options: .atomic)
        
    }
    
}
