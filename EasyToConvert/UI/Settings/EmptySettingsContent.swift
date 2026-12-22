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
    
    init(viewModel: EmptySettingsViewModel) {
        self.viewModel = viewModel
    }

    
    func canPresent() -> Bool {
        true
    }
    
    func makeView() -> AnyView {
        AnyView(EmptySettingsContentView(viewModel: viewModel))
    }
    
    
}


private struct EmptySettingsContentView: View {
    
    let viewModel:EmptySettingsViewModel
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(viewModel.hint)
                .font(.system(size: 15))
                .foregroundStyle(Color(white: 0.45))
                .padding(.horizontal, 28)
                .padding(.top, 24)
            VStack(spacing: 14) {
                ForEach(viewModel.sectionTitles, id: \.self) { title in
                    sectionRow(title)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            Spacer()
        }
    }
    
    private func sectionRow(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundStyle(Color(white: 0.15))
            Spacer()
            Image(systemName: "chevron.down")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(white: 0.25))
        }
        .padding(.horizontal, 18)
        .frame(height: 52)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(white: 0.88), lineWidth: 1)
        )
    }
}

