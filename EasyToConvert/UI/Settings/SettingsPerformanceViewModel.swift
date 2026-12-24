//
//  SettingsPerformanceViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/23.
//

import Foundation
import Observation

@Observable
final class SettingsPerformanceViewModel {
    let config: PerformanceConfig
    private(set) var maxConcurrent: Int
    private(set) var maxMemoryMB: Int
    
    private let store = PerformanceSettingsStore()
    
    init(config: PerformanceConfig = BundlePerformanceConfigLoader().load()) {
        self.config = config
        let store = PerformanceSettingsStore()
        maxConcurrent = config.concurrentConversion.clamped(store.loadConcurrent() ?? config.concurrentConversion.default)
        maxMemoryMB = config.inMemoryFileSizeMB.clamped(store.loadMemoryMB() ?? config.inMemoryFileSizeMB.default)
    }
    
    var concurrentCaption: String {
        let range = config.concurrentConversion
        return L10n.text("settings.performance.concurrentCaption") + "（\(range.minimum)–\(range.maximum)）"
    }
    
    var memoryHint: String {
        L10n.text("settings.performance.memoryHint") + " \(config.inMemoryFileSizeMB.default) MB。"
    }
    func setMaxConcurrent(_ value: Int) {
        maxConcurrent = config.concurrentConversion.clamped(value)
        store.saveConcurrent(maxConcurrent)
    }
    func setMaxMemoryMB(_ value: Int) {
        maxMemoryMB = config.inMemoryFileSizeMB.clamped(value)
        store.saveMemoryMB(maxMemoryMB)
    }
    func resetMemoryLimit() {
        setMaxMemoryMB(config.inMemoryFileSizeMB.default)
    }
}
