//
//  OutputFileNamer.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct OutputFileNamer {
    func destinationURL(for source: URL, in folder: URL, format: ImageFormat) -> URL {
        let base = source.deletingPathExtension().lastPathComponent
        var candidate = folder
            .appendingPathComponent(base)
            .appendingPathExtension(format.fileExtension)
        var index = 1
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = folder
                .appendingPathComponent("\(base) (\(index))")
                .appendingPathExtension(format.fileExtension)
            index += 1
        }
        return candidate
    }
}
