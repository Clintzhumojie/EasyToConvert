//
//  ConversionView.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import SwiftUI

struct ConversionView: View {
    let viewModel: ConversionViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            dropArea
            if !viewModel.items.isEmpty {
                sliderMenuBar
            }
            bottomBar
        }
        .padding(20)
        .frame(minWidth: 420, minHeight: 480)
        .background(Color(white:1))
    }
    
    private var dropArea: some View {
        Group {
            if viewModel.items.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 36))
                        .foregroundStyle(.secondary)
                    Text(L10n.text("conversion.dropHint"))
                        .multilineTextAlignment(.center)
                        .font(.title)
                        .foregroundStyle(.secondary)
                }
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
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
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            viewModel.addFiles(ImageFilePicker.pickImages())
        }
        .dropDestination(for: URL.self) { urls, _ in
            viewModel.addFiles(urls)
            return true
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [7, 5]))
                .foregroundStyle(.secondary.opacity(0.5))
        }
    }
    
    private var bottomBar: some View {
        HStack {
            HStack(spacing: 12) {
                formatMenu
                Button {
                    
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 12))
                        .foregroundStyle(Color(white:0.2))
                        .frame(width: 48, height: 48)
                        .background(Color(white: 0.96))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

            }
            Spacer()
            Button {
                let folder = OutputFolderPicker.pickFolder()
                Task {
                    await viewModel.convert(to: folder)
                }
            } label: {
                HStack(spacing: 14) {
                    Text(L10n.text("conversion.convert"))
                        .font(.system(size: 16, weight: .medium))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .regular))
                }
                .foregroundStyle(.white)
                .frame(width: 160, height: 48)
                .background(Color(red:0.27, green: 0.21, blue: 0.84))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canStartConversion)

        }
    }
    
    private var formatMenu: some View {
        Menu {
            ForEach(viewModel.catalog.categories) { category in
                Section(L10n.text(String.LocalizationValue(category.titleKey))) {
                    ForEach(category.formats) { format in
                        Button(format.title) {
                            viewModel.selectFormat(id: format.id)
                        }
                    }
                }
            }
        } label: {
            HStack {
                Text(viewModel.selectedTitle)
                    .font(.system(size: 16))
            }
        }
        .frame(width: 160, height: 48)
        .menuStyle(.borderlessButton)
        .background(Color.yellow)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var sliderMenuBar: some View {
        HStack(spacing: 14) {
            Text(L10n.text("conversion.higherQuality"))
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.25))
            
           Slider(
               value: Binding(
                   get: { viewModel.compressionLevel },
                   set: { viewModel.setCompressionLevel($0) }
               ),
               in: 0...1
           )
           
            Text(L10n.text("conversion.smallerFile"))
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.25))
            
            Button {
                viewModel.resetCompression()
                
            } label: {
                let title = viewModel.isCompressionCustomized
                    ? L10n.text("conversion.reset")
                    : L10n.text("conversion.default")
                let titleColor = viewModel.isCompressionCustomized
                    ? Color(white: 0.15)
                    : Color(white: 0.45)
                Text(title)
                    .font(.system(size: 13))
                    .foregroundStyle(titleColor)
                    .frame(width: 96, height: 28)
                    .background(Color(white: 0.93))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            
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
