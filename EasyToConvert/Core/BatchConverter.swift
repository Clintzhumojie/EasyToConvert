//
//  BatchConverter.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct BatchConverter {
    let namer: OutputFileNamer
    
    func convert(items: [ConversionItem],
                 converter: any FileConverter,
                 destinations: [URL],
                 format: ImageFormat,
                 options: ConversionOptions,
                 onUpdate: @escaping @Sendable (UUID, ConversionStatus?, Double?) -> Void) async -> [ConversionItem] {
        var result = items
        for index in result.indices {
            let source = result[index].sourceURL
            let id = result[index].id
            let destination: URL
            if destinations.indices.contains(index) {
                destination = destinations[index]
            } else {
                let folder = source.deletingLastPathComponent()
                destination = namer.destinationURL(for: source, in: folder, format: format)
            }
            result[index].status = .converting
            result[index].progress = 0
            onUpdate(id, .converting, 0)
            do {
                let output = try await converter.convert(
                    source,
                    to: destination,
                    options: options
                ) { value in
                    onUpdate(id, nil, value)
                }
                result[index].status = .succeeded(output)
                result[index].progress = 1
                onUpdate(id, .succeeded(output), 1)
            } catch {
                let status = ConversionStatus.failed(error.localizedDescription)
                result[index].status = status
                onUpdate(id, status, nil)
            }
        }
        return result
    }
}
