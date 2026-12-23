//
//  ExternalToolLocator.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation

struct ExternalToolLocator {
    private static var cachedURLs: [String: URL] = [:]
    
    func clearCache(for tool: ExternalTool) {
        Self.cachedURLs[tool.id] = nil
    }
    
    func hasInstalledFiles(_ tool: ExternalTool) -> Bool {
        if ToolPathStore().path(for: tool.id) != nil {
            return true
        }
        let managed = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".EasyToConvert", isDirectory: true)
            .appendingPathComponent(tool.id, isDirectory: true)
            .appendingPathComponent(tool.managedExecutableRelativePath)
        return FileManager.default.fileExists(atPath: managed.path)
    }

    func locate(_ tool: ExternalTool) -> URL? {
         if let cached = Self.cachedURLs[tool.id] {
             return cached
         }
         for url in candidates(for: tool) where isValid(url, tool: tool) {
             Self.cachedURLs[tool.id] = url
             return url
         }
         return nil
     }
    
    func locateAsync(_ tool: ExternalTool) async -> URL? {
        if let cached = Self.cachedURLs[tool.id] {
            return cached
        }
        for url in candidates(for: tool) {
            if await isValidAsync(url, tool: tool) {
                Self.cachedURLs[tool.id] = url
                return url
            }
        }
        return nil
    }
    
    private func candidates(for tool: ExternalTool) -> [URL] {
        if let custom = ToolPathStore().path(for: tool.id) {
            return [custom]
        }
        
        var urls: [URL] = []
        let managedRoot = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".EasyToConvert", isDirectory: true)
            .appendingPathComponent(tool.id, isDirectory: true)
        urls.append(managedRoot.appendingPathComponent(tool.managedExecutableRelativePath))
        urls.append(contentsOf: tool.candidatePaths.map({
            URL(fileURLWithPath: $0)
        }))
        let path = ProcessInfo.processInfo.environment["PATH"] ?? ""
        for directory in path.split(separator: ":") {
            urls.append(URL(fileURLWithPath: String(directory)).appendingPathComponent(tool.id))
        }
        return urls
    }
    
    private func isValid(_ url: URL, tool: ExternalTool) -> Bool {
        
        guard FileManager.default.isExecutableFile(atPath: url.path) else {
            return false
        }
        
        let process = Process()
        process.executableURL = url
        process.arguments = tool.verifyArguments
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output
        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            return false
        }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        let text = String(data: data, encoding: .utf8) ?? ""
        return process.terminationStatus == 0 && text.contains(tool.expectedOutput)
    }
    
    private func isValidAsync(_ url: URL, tool: ExternalTool) async -> Bool {
        guard FileManager.default.isExecutableFile(atPath: url.path) else {
            return false
        }

        let process = Process()
        process.executableURL = url
        process.arguments = tool.verifyArguments
        let output = Pipe()
        process.standardOutput = output
        process.standardError = output

        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                process.terminationHandler = { _ in
                    continuation.resume()
                }
                do {
                    try process.run()
                } catch {
                    process.terminationHandler = nil
                    continuation.resume(throwing: error)
                }
            }
        } catch {
            return false
        }

        let data = output.fileHandleForReading.readDataToEndOfFile()
        let text = String(data: data, encoding: .utf8) ?? ""
        return process.terminationStatus == 0 && text.contains(tool.expectedOutput)
    }
}
