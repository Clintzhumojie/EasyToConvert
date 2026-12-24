//
//  PerformanceSettingsStore.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/23.
//

import Foundation

struct PerformanceSettingsStore {
    private let concurrentKey = "max_concurrent_tasks"
    private let memoryKey = "max_in_memory_file_size_mb"
    
    private static var fileURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("EasyToConvert", isDirectory: true)
            .appendingPathComponent("settings.json")
    }
    
    func loadConcurrent() -> Int? {
        intValue(for: concurrentKey)
    }
    
    func loadMemoryMB() -> Int? {
        intValue(for: memoryKey)
    }
    
    func saveConcurrent(_ value: Int) {
        save(value, for: concurrentKey)
    }
    
    func saveMemoryMB(_ value: Int) {
        save(value, for: memoryKey)
    }

    
    private func intValue(for key: String) -> Int? {
        guard let data = try? Data(contentsOf: Self.fileURL),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String : Any] else {
            return nil
        }
        return (json[key] as? NSNumber)?.intValue
    }
    
    private func save(_ value: Int, for key: String) {
        let directory = Self.fileURL.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var json: [String: Any] = [:]
        if let data = try? Data(contentsOf: Self.fileURL),
           let saved = try? JSONSerialization.jsonObject(with: data) as? [String : Any] {
            json = saved
        }
        json[key] = value
        guard let data = try? JSONSerialization.data(withJSONObject: json) else {
            return
        }
        try? data.write(to: Self.fileURL, options: .atomic)
    }
}
