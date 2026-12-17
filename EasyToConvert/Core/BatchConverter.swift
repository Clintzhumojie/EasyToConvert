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
                 outputFolder: URL?,
                 format: ImageFormat,
                 options: ConversionOptions) async -> [ConversionItem] {
        var result = items
        for index in result.indices {
            let source = result[index].sourceURL
            let folder = outputFolder ?? source.deletingLastPathComponent()
            let destination = namer.destinationURL(for: source, in: folder, format: format)
            result[index].status = .converting
            do {
                let output = try await converter.convert(source, to: destination, options: options)
                result[index].status = .succeeded(output)
            } catch {
                result[index].status = .failed(error.localizedDescription)
            }
        }
        return result
    }
}
