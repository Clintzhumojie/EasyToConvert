//
//  MagicConverter.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation
import UniformTypeIdentifiers

private final class MagickProgressReader: @unchecked Sendable {
    private let lock = NSLock()
    private var buffer = Data()
    private var highest = 0.0
    private let progress: ConversionProgressHandler

    init(progress: @escaping ConversionProgressHandler) {
        self.progress = progress
    }

    func append(_ data: Data) {
        guard !data.isEmpty else { return }
        var lines: [String] = []
        lock.lock()
        buffer.append(data)
        while let index = buffer.firstIndex(where: { $0 == 0x0D || $0 == 0x0A }) {
            let lineData = buffer.subdata(in: buffer.startIndex..<index)
            buffer.removeSubrange(buffer.startIndex...index)
            if let line = String(data: lineData, encoding: .utf8), !line.isEmpty {
                lines.append(line)
            }
        }
        lock.unlock()
        for line in lines {
            handle(line)
        }
    }

    private func handle(_ line: String) {
        let pattern = #"^([A-Za-z]+)/.*?,\s*(\d+)% complete"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return }
        let range = NSRange(line.startIndex..<line.endIndex, in: line)
        guard let match = regex.firstMatch(in: line, range: range),
              let phaseRange = Range(match.range(at: 1), in: line),
              let percentRange = Range(match.range(at: 2), in: line),
              let percent = Double(line[percentRange]) else {
            return
        }
        let phase = String(line[phaseRange])
        let fraction = min(max(percent / 100, 0), 1)
        let mapped: Double
        switch phase {
        case "Load":
            mapped = fraction * 0.5
        case "Save":
            mapped = 0.5 + fraction * 0.5
        default:
            mapped = 0.45 + fraction * 0.1
        }
        lock.lock()
        highest = max(highest, mapped)
        let value = highest
        lock.unlock()
        progress(value)
    }
}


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
        try await convert(source, to: destination, options: options, progress: { _ in })
    }
    func convert(
        _ source: URL,
        to destination: URL,
        options: ConversionOptions,
        progress: @escaping ConversionProgressHandler
    ) async throws -> URL {
        guard canConvert(source) else {
            throw ConversionError.unsupportedFile
        }
        guard FileManager.default.isExecutableFile(atPath: magickURL.path) else {
            throw ConversionError.cannotRead
        }
        var arguments = ["-monitor", source.path]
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
            let side = options.icoSize.pixelSize
            arguments += [
                "-resize", "\(side)x\(side)",
                "-background", "none",
                "-gravity", "center",
                "-extent", "\(side)x\(side)"
            ]
            if options.icoSize == .multi {
                arguments += ["-define", "icon:auto-resize=256,128,64,48,32,24,16"]
            }
        }
        if destination.pathExtension.lowercased() == "bmp" {
            arguments += ["-define", "bmp:format=bmp3"]
        }
        arguments.append(destination.path)
        let process = Process()
        process.executableURL = magickURL
        process.arguments = arguments
        let errorPipe = Pipe()
        let reader = MagickProgressReader(progress: progress)
        process.standardError = errorPipe
        process.standardOutput = FileHandle.nullDevice
        errorPipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if data.isEmpty {
                handle.readabilityHandler = nil
                return
            }
            reader.append(data)
        }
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
        errorPipe.fileHandleForReading.readabilityHandler = nil
        reader.append(errorPipe.fileHandleForReading.readDataToEndOfFile())
        guard process.terminationStatus == 0,
              FileManager.default.fileExists(atPath: destination.path) else {
            throw ConversionError.cannotWrite
        }
        progress(1)
        return destination
    }
}


