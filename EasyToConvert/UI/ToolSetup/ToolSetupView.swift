//
//  ToolSetupView.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import SwiftUI

struct ToolSetupView: View {
    
    let viewModel: ToolSetupViewModel
    var onFinished:() -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            content
        }
        .padding(28)
        .frame(width: 460, height: 320)
        .task {
            viewModel.check()
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .checking:
            ProgressView()
            Text(L10n.text("tool.setup.checking"))
        case .welcome:
            Text(L10n.text("tool.setup.welcome"))
                .font(.title2)
            Text(welcomeDetail)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(ExternalToolCatalog.requiredAtLaunch) { tool in
                    HStack {
                        Text(tool.displayName)
                        Spacer()
                        if isMissing(tool) {
                            Button(L10n.text("tool.setup.install")) {
                                Task {
                                    await viewModel.install(tool)
                                }
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.green)
                        } else {
                            Button(L10n.text("tool.setup.installed")) {}
                                .buttonStyle(.plain)
                                .foregroundStyle(.secondary)
                                .disabled(true)
                        }
                    }
                }
            }
            Spacer()
            Button(primaryTitle) {
                Task {
                    if await viewModel.performPrimaryAction() {
                        onFinished()
                    }
                }
            }
        case .installing:
            ProgressView()
            Text(L10n.text(String.LocalizationValue(viewModel.progressKey)))
        case .failed:
            Text(L10n.text("tool.setup.failed"))
                .font(.title2)
            Spacer()
            Button(L10n.text("tool.setup.tryAgain")) {
                Task {
                    _ = await viewModel.performPrimaryAction()
                }
            }
            Button(L10n.text("tool.setup.installManually")) {
                viewModel.showManual()
            }
        case .manual:
            Text(L10n.text("tool.setup.manualTitle"))
                .font(.title2)
            Text(L10n.text("tool.setup.manualDetail"))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Text("brew install imagemagick")
                .font(.system(.body, design: .monospaced))
            Spacer()
            Button(L10n.text("tool.setup.tryAgain")) {
                viewModel.check()
            }
        }
    }
    
    private func isMissing(_ tool: ExternalTool) -> Bool {
        viewModel.missingTools.contains { $0.id == tool.id }
    }
    
    private var welcomeDetail: String {
        if viewModel.missingTools.isEmpty {
            return L10n.text("tool.setup.noDownload")
        }
        if viewModel.primaryAction == .chooseTools {
            let names = viewModel.missingTools
                .map(\.displayName)
                .joined(separator: ", ")
            return String(format: L10n.text("tool.setup.manualNeeded"), names)
        }
        return L10n.text("tool.setup.willInstall")
    }
    
    private var primaryTitle: String {
        switch viewModel.primaryAction {
        case .setUp:
            return L10n.text("tool.setup.setUp")
        case .continueSetup:
            return L10n.text("tool.setup.continue")
        case .chooseTools:
            return L10n.text("tool.setup.chooseTools")
        case .tryAgain:
            return L10n.text("tool.setup.tryAgain")
        }
    }
}

//#Preview {
//    ToolSetupView()
//}

