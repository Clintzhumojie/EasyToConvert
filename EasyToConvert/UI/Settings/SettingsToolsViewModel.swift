//
//  SettingsToolsViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import AppKit
import Foundation
import Observation

@Observable
final class SettingsToolsViewModel {
    enum Status {
        case checking
        case available
        case unavailable
        case broken
        case installing
    }

    let tools = ExternalToolCatalog.settingsTools
    private(set) var statuses: [String: Status] = [:]
    private(set) var locations: [String: URL] = [:]

    private let locator = ExternalToolLocator()
    private let installer = ExternalToolInstaller()
    private let pathStore = ToolPathStore()

    func status(for tool: ExternalTool) -> Status {
        statuses[tool.id] ?? .checking
    }

    func refreshAll() async {
        for tool in tools {
            await refresh(tool)
        }
    }

    func refresh(_ tool: ExternalTool) async {
        if statuses[tool.id] == .installing {
            return
        }
        await updateStatus(tool)
    }

    private func updateStatus(_ tool: ExternalTool) async {
        statuses[tool.id] = .checking
        locator.clearCache(for: tool)
        let found = await locator.locateAsync(tool)
        locations[tool.id] = found
        if found != nil {
            statuses[tool.id] = .available
        } else if locator.hasInstalledFiles(tool) {
            statuses[tool.id] = .broken
        } else {
            statuses[tool.id] = .unavailable
        }
    }

    func changeLocation(for tool: ExternalTool) async {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }

        var isDirectory: ObjCBool = false
        let executable: URL
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue {
            executable = url.appendingPathComponent(tool.managedExecutableRelativePath)
        } else {
            executable = url
        }
        pathStore.save(executable, for: tool.id)
        await refresh(tool)
    }

    func reveal(_ tool: ExternalTool) {
        guard let url = locations[tool.id] else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func install(_ tool: ExternalTool) async {
        guard statuses[tool.id] != .installing else { return }
        statuses[tool.id] = .installing
        pathStore.remove(for: tool.id)
        do {
            try await installer.install(tool) { _ in }
            await updateStatus(tool)
        } catch {
            await updateStatus(tool)
        }
    }
}
