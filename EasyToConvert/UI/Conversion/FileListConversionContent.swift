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
        VStack(spacing: 8) {
            HStack {
                Spacer()
                Button {
                    viewModel.clearFiles()
                } label: {
                    Text(L10n.text("conversion.removeAll"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color(white: 0.2))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 6)
        
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(viewModel.items) { item in
                        fileRow(item)
                    }
                }
                .padding(.horizontal, 16)
            }
            Button {
                viewModel.showComparePreview()
            } label: {
                Text(L10n.text("conversion.comparePreview"))
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.25))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.plain)

        }
    }
    
    private func fileRow(_ item: ConversionItem) -> some View {
        HStack(spacing: 12) {
            thumbnail(for: item.sourceURL)
            Spacer(minLength: 8)
            
            VStack(spacing: 4) {
                Text(item.sourceURL.lastPathComponent)
                    .font(.system(size: 15))
                    .foregroundStyle(Color(white: 0.15))
                    .lineLimit(1)
                statusText(for: item.status)
            }
            Spacer(minLength: 8)
            Button {
                viewModel.removeFiles(id: item.id)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color(white: 0.25))
                    .frame(width: 28, height: 28)
                    .background(Color(white: 0.94))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.text("conversion.removeFile"))
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(white: 0.9))
                .frame(height: 1)
        }
    }
    
    @ViewBuilder
    private func thumbnail(for url: URL) -> some View {
        if let image = NSImage(contentsOf: url) {
            Image(nsImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 36)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 4))
        } else {
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(white: 0.92))
                .frame(width: 56, height: 56)
        }
    }
    
    @ViewBuilder
    private func statusText(for status: ConversionStatus) -> some View {
        switch status {
        case .waiting:
            EmptyView()
        case .converting:
            Text(L10n.text("conversion.converting"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        case .succeeded(let url):
            Text(url.lastPathComponent)
                .font(.system(size: 12))
                .foregroundStyle(.green)
        case .failed:
            Text(L10n.text("conversion.failed"))
                .font(.system(size: 12))
                .foregroundStyle(.red)
        }
    }
    
}
