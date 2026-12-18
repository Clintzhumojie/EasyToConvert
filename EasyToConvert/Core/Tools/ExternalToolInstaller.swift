//
//  ExternalToolInstaller.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation
import CryptoKit

enum ExternalToolInstallError: Error {
    case noDownload
    case badResponse
    case checksumMismatch
    case extractFailed
    case verifyFailed
}

struct ExternalToolInstaller {
    private let locator = ExternalToolLocator()
    private let source = ToolBundleSource.current
    
    static var currentArchitecture: String {
        #if arch(arm64)
        return "arm64"
        #elseif arch(x86_64)
        return "x86_64"
        #else
        return "unknown"
        #endif
    }
    
    func canDownload(_ tool: ExternalTool) -> Bool {
        download(for: tool) != nil && downloadURL(for: tool) != nil
    }
    
    func install(_ tool: ExternalTool, process: (String)->Void) async throws {
        guard let item = download(for: tool),
              let url = downloadURL(for: tool) else {
            throw ExternalToolInstallError.noDownload
        }
        
        process("tool.setup.downloading")
        let (temppraryFile, response) = try await URLSession.shared.download(from: url)
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw ExternalToolInstallError.badResponse
        }
        
        process("tool.setup.verifying")
        let data = try Data(contentsOf: temppraryFile)
        let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        guard digest == item.sha256.lowercased() else {
            throw ExternalToolInstallError.checksumMismatch
        }
        
        process("tool.setup.installing")
        let fileManager = FileManager.default
        let extractDirectory = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try fileManager.createDirectory(at: extractDirectory, withIntermediateDirectories: true)
        defer {try? fileManager.removeItem(at: extractDirectory)}
        try extract(temppraryFile, to: extractDirectory)
        
        let extractedItems = try fileManager.contentsOfDirectory(at: extractDirectory,
                                                                 includingPropertiesForKeys: [.isDirectoryKey])
        let sourceRoot: URL
        if extractedItems.count == 1,
           (try extractedItems[0].resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true {
            sourceRoot = extractedItems[0]
        } else {
            sourceRoot = extractDirectory
        }
        
        let destination = fileManager.homeDirectoryForCurrentUser
            .appendingPathComponent(".EasyToConvert", isDirectory: true)
            .appendingPathComponent(tool.id, isDirectory: true)
        
        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        try fileManager.createDirectory(at: destination, withIntermediateDirectories: true)
        for itemURL in try fileManager.contentsOfDirectory(at: sourceRoot, includingPropertiesForKeys: nil) {
            try fileManager.moveItem(at: itemURL, to: destination.appendingPathComponent(itemURL.lastPathComponent))
        }
        process("tool.setup.testing")
        guard locator.locate(tool) != nil else {
            throw ExternalToolInstallError.verifyFailed
        }
        

    }
    
    private func download(for tool: ExternalTool) -> ToolDownload? {
        tool.downloads.first {$0.architecture == Self.currentArchitecture}
    }
    
    private func downloadURL(for tool: ExternalTool) -> URL? {
        guard let item = download(for: tool) else {
            return nil
        }
        if let url = item.url {
            return url
        }
        guard let base = source.fallbackBaseURL,
              !source.defaultBundle.isEmpty else {
            return nil
        }
        return ToolDownloadURL.fallback(baseURL: base, bundle: source.defaultBundle, asset: item.asset)
    }
    
    private func extract(_ archive: URL, to directory: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/tar")
        process.arguments = ["-xf", archive.path, "-C", directory.path]
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw ExternalToolInstallError.extractFailed
        }
    }
}


