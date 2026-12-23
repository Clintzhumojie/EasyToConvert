//
//  EmptySettingsContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import SwiftUI
import AppKit

struct EmptySettingsContent: ContentProviding {
    
    private let viewModel: EmptySettingsViewModel
    private let toolsViewModel: SettingsToolsViewModel
    
    init(viewModel: EmptySettingsViewModel, toolsViewModel: SettingsToolsViewModel) {
        self.viewModel = viewModel
        self.toolsViewModel = toolsViewModel
    }

    
    func canPresent() -> Bool {
        true
    }
    
    func makeView() -> AnyView {
        AnyView(EmptySettingsContentView(viewModel: viewModel, toolsViewModel: toolsViewModel))
    }
    
    
}


private struct EmptySettingsContentView: View {
    
    let viewModel:EmptySettingsViewModel
    let toolsViewModel: SettingsToolsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(viewModel.hint)
                .font(.system(size: 15))
                .foregroundStyle(Color(white: 0.45))
                .padding(.horizontal, 28)
                .padding(.top, 24)
            VStack(spacing: 14) {
                ForEach(viewModel.sections) { section in
                    sectionRow(section)
                    if section.id == "tools", viewModel.isToolsExpanded {
                        SettingsToolsListView(viewModel: toolsViewModel)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            Spacer()
        }
    }
    
    private func sectionRow(_ section: SettingsSection) -> some View {
        Button {
            if section.id == "tools" {
                viewModel.toggleTools()
            }
        } label: {
            HStack {
                Text(section.title)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(white: 0.15))
                Spacer()
                Image(systemName: section.id == "tools" && viewModel.isToolsExpanded ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(white: 0.25))
            }
            .padding(.horizontal, 18)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(white: 0.88), lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

