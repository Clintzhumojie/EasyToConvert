//
//  PerformanceConfig.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/23.
//

import Foundation

struct PerformanceRange: Decodable {
    let minimum: Int
    let maximum: Int
    let `default`: Int
    let step: Int
    
    func clamped(_ value: Int) -> Int {
        min(max(value, minimum), maximum)
    }
    
    var sliderRange: ClosedRange<Double> {
        let lower = Double(minimum)
        let upper = Double(max(maximum,minimum + 1))
        return lower...upper
    }
    
    var sliderStep: Double {
        Double(max(step, 1))
    }
}

struct PerformanceConfig: Decodable {
    let concurrentConversion: PerformanceRange
    let inMemoryFileSizeMB: PerformanceRange
    static let fallback = PerformanceConfig(concurrentConversion: PerformanceRange(minimum: 1, maximum: 20, default: 3, step: 1),
                                            inMemoryFileSizeMB: PerformanceRange(minimum: 10, maximum: 1000, default: 500, step: 10))
}

struct BundlePerformanceConfigLoader {
    func load() -> PerformanceConfig {
        guard let url = Bundle.main.url(forResource: "PerformanceConfig", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let config = try? JSONDecoder().decode(PerformanceConfig.self, from: data),
              config.concurrentConversion.minimum <= config.concurrentConversion.maximum,
              config.inMemoryFileSizeMB.minimum <= config.inMemoryFileSizeMB.maximum else {
            return .fallback
        }
        return config
    }
}
