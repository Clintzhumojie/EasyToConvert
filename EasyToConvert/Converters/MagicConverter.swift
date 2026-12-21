//
//  MagicConverter.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation
import UniformTypeIdentifiers

struct MagicConverter: FileConverter {
    let magickURL: URL
    let outputFormat: ImageFormat
    let supportedInputs: [ImageFormat]
    
    
    func canConvert(_ source: URL) -> Bool {
        
        guard let type = UTType(filenameExtension: source.pathExtension),
              type.conforms(to: .image) else {
            return false
        }
        if supportedInputs.isEmpty {
            return true
        }
        
        return supportedInputs.contains{ type.conforms(to: $0.utType)}
        
    }
    
    func convert(_ source: URL, to destination: URL, options: ConversionOptions) async throws -> URL {
        guard canConvert(source) else {
            throw ConversionError.unsupportedFile
        }
        guard FileManager.default.isExecutableFile(atPath: magickURL.path) else {
            throw ConversionError.cannotRead
        }
        var arguments = [source.path]
        arguments += MagickCompressionArguments.make(
            for: options.compression,
            outputExtension: destination.pathExtension
        )
        
        if let crop = options.crop, crop.width > 0, crop.height > 0 {
            let width = Int(crop.width.rounded())
            let height = Int(crop.height.rounded())
            let x = Int(crop.x.rounded())
            let y = Int(crop.y.rounded())
            arguments += ["+repage", "-crop", "\(width)x\(height)+\(x)+\(y)", "+repage"]
        }
        
        if destination.pathExtension.lowercased() == "ico" {
            arguments += [
                "-resize", "48x48",
                "-background", "none",
                "-gravity", "center",
                "-extent", "48x48"
            ]
        }
        arguments.append(destination.path)
        let process = Process()
        process.executableURL = magickURL
        process.arguments = arguments
        process.standardError = Pipe()
        process.standardOutput = Pipe()
        print("Local ImageMagick command: \(magickURL.path) \(arguments.joined(separator: " "))")
        
        try await withCheckedThrowingContinuation { (continiation: CheckedContinuation<Void, Error>) in
            process.terminationHandler = {_ in
                continiation.resume()
            }
            do {
                try process.run()
            } catch {
                continiation.resume(throwing: error)
            }
        }
        guard process.terminationStatus == 0,
              FileManager.default.fileExists(atPath: destination.path) else {
            throw ConversionError.cannotWrite
        }
        return destination
    }
}
