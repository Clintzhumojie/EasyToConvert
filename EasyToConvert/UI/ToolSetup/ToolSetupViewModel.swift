//
//  ToolSetupViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation
import Observation

@Observable
final class ToolSetupViewModel {
    enum Phase {
        case checking
        case welcome
        case installing
        case failed
        case manual
    }
    
    enum PrimaryAction {
        case setUp
        case continueSetup
        case chooseTools
        case tryAgain
    }
    
    private(set) var phase: Phase = .checking
    private(set) var primaryAction: PrimaryAction = .continueSetup
    private(set) var progressKey = "tool.setup.checking"
    private(set) var missingTools: [ExternalTool] = []
    
    private let store = ToolSetupStore()
    private let locator = ExternalToolLocator()
    private let installer = ExternalToolInstaller()
    
    func check() {
        phase = .checking
        missingTools = ExternalToolCatalog.requiredAtLaunch.filter { locator.locate($0) == nil}
        if missingTools.isEmpty {
            primaryAction = .continueSetup
            phase = .welcome
        }
        else if missingTools.contains(where: {!installer.canDownload($0)}) {
            primaryAction = .chooseTools
            phase = .welcome
        } else {
            primaryAction = .setUp
            phase = .welcome
        }
    }
    
    func performPrimaryAction() async -> Bool {
        switch primaryAction {
        case .continueSetup:
            return finish()
        case .chooseTools:
            phase = .manual
            return false
        case .setUp, .tryAgain:
            await installMissing()
            return false
        }
    }
    
    func install(_ tool: ExternalTool) async {
        guard installer.canDownload(tool) else {
            phase = .manual
            return
        }
        phase = .installing
        do {
            try await installer.install(tool) { key in
                progressKey = key
            }
            check()
        } catch {
            phase = .failed
        }
    }
    
    func finish() -> Bool {
        do {
            try store.rememberCompleted()
            return true
        } catch {
            phase = .failed
            return false
        }
    }
    
    private func installMissing() async {
        phase = .installing
        do {
            for tool in missingTools where locator.locate(tool) == nil {
                try await installer.install(tool) { key in
                    progressKey = key
                }
            }
            check()
        } catch {
            phase = .failed
        }
    }
    
    func showManual() {
        phase = .manual
    }
}
