//
//  FileListConversionContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI

struct FileListConversionContent: ConversionContentProviding {
    func canPresent(_ viewModel: ConversionViewModel) -> Bool {
        !viewModel.items.isEmpty
    }
    
    func makeView(_ viewModel: ConversionViewModel) -> AnyView {
        AnyView(FileListConversionView(viewModel: viewModel))
    }
}


private struct FileListConversionView: View {
    let viewModel: ConversionViewModel
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                ForEach(viewModel.items) { item in
                    HStack {
                        Text(item.sourceURL.lastPathComponent)
                        Spacer()
                        statusText(for: item.status)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(16)
        }
    }
    
    @ViewBuilder
    private func statusText(for status: ConversionStatus) -> some View {
        switch status {
        case .waiting:
            EmptyView()
        case .converting:
            Text(L10n.text("conversion.converting"))
                .foregroundStyle(.secondary)
        case .succeeded(let url):
            Text(url.lastPathComponent)
                .foregroundStyle(.green)
        case .failed:
            Text(L10n.text("conversion.failed"))
                .foregroundStyle(.red)
        }
    }
    
}
