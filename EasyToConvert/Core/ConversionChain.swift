//
//  ConversionChain.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/24.
//

import Foundation

struct ConversionChainStep {
    let converter: any FileConverter
    let outputExtension: String
}


struct ConversionChain: FileConverter {
    let steps: [ConversionChainStep]
    
    func canConvert(_ source: URL) -> Bool {
        steps.first?.converter.canConvert(source) ?? false
    }
    
    func convert(_ source: URL, to destination: URL, options: ConversionOptions) async throws -> URL {
        try await convert(source, to: destination, options: options, progress: { _ in })
    }

    func convert(
        _ source: URL,
        to destination: URL,
        options: ConversionOptions,
        progress: @escaping ConversionProgressHandler
    ) async throws -> URL {
        guard !steps.isEmpty else {
            throw ConversionError.unsupportedFile
        }

        var tempDirectory: URL?
        if steps.count > 1 {
            let directory = FileManager.default.temporaryDirectory
                .appendingPathComponent("EasyToConvertChain-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            tempDirectory = directory
        }

        defer {
            if let tempDirectory {
                try? FileManager.default.removeItem(at: tempDirectory)
            }
        }

        var current = source
        let stepCount = Double(steps.count)
        for index in steps.indices {
            let step = steps[index]
            let output: URL
            if index == steps.count - 1 {
                output = destination
            } else {
                guard let tempDirectory else {
                    throw ConversionError.cannotWrite
                }
                output = tempDirectory
                    .appendingPathComponent("step-\(index)")
                    .appendingPathExtension(step.outputExtension)
            }
            let stepIndex = Double(index)
            current = try await step.converter.convert(
                current,
                to: output,
                options: options
            ) { value in
                let clamped = min(max(value, 0), 1)
                progress((stepIndex + clamped) / stepCount)
            }
            progress(Double(index + 1) / stepCount)
        }
        return current
    }
}
