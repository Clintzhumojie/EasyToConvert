//
//  ConversionView.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import SwiftUI
import AppKit

struct ConversionView: View {
    let viewModel: ConversionViewModel
    @State private var isFormatMenuOpen = false
    @State private var isSliderEditing = false
    @Environment(\.openWindow) private var openWindow
    
    var body: some View {
        VStack(spacing: 16) {
            contentArea
            if viewModel.isCropping {
                CropControlsBar(viewModel: viewModel)
                if viewModel.selectedOutputFormat?.fileExtension == "ico" {
                    IcoSizeBar(viewModel: viewModel)
                }
            } else if !viewModel.items.isEmpty,
                      viewModel.selectedOutputFormat?.fileExtension == "ico" {
                IcoSizeBar(viewModel: viewModel)
            } else if !viewModel.items.isEmpty,
                        viewModel.selectedOutputFormat?.fileExtension != "bmp",
                      viewModel.selectedOutputFormat?.fileExtension != "pcx" {
                sliderMenuBar
            }
            if viewModel.isShowingListPreview, viewModel.items.count > 1 {
                previewNavigationBar
            }
            bottomBar
        }
        .padding(20)
        .frame(minWidth: 420, minHeight: 480)
        .background(Color(white:1))
        .environment(\.colorScheme, .light)
        .overlay {
            if showsPreviewLoading {
                previewLoadingOverlay
            }
        }
        .sheet(isPresented: Binding(
            get: { viewModel.isShowingProgress },
            set: { presented in
                if !presented {
                    viewModel.closeProgressDialog()
                }
            }
        )) {
            ConversionProgressView(viewModel: viewModel)
                .interactiveDismissDisabled(!viewModel.isBatchFinished)
        }
    }
    
    private var contentArea: some View {
        ContentSelector(providers: [
            ImageCropConversionContent(viewModel: viewModel),
            ImageComparisonConversionContent(viewModel: viewModel),
            FileListConversionContent(viewModel: viewModel),
            EmptyConversionContent(viewModel: viewModel)
        ]).content()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                guard !viewModel.isCropping else { return }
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
                    openWindow(id: "settings")
                    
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
            if viewModel.showsSavedActions {
                savedActions
            } else {
            Button {
                guard let format = viewModel.selectedOutputFormat else { return }
                guard let destinations = OutputSavePanel.chooseDestinations(
                    for: viewModel.items.map(\.sourceURL),
                    format: format
                ) else {
                    return
                }
                viewModel.beginProgress(destinations: destinations)
                Task {
                    await viewModel.convert(to: destinations)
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
    }
    
    private var savedActions: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.openSavedFolder()
            } label: {
                Image(systemName: "folder")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Color(red: 76/255, green: 155/255, blue: 103/255))
                    .frame(width: 48, height: 48)
                    .background(Color.white)
                    .overlay {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(red: 76/255, green: 155/255, blue: 103/255), lineWidth: 1.5)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.text("conversion.openSavedFolder"))

            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                    .font(.system(size: 16, weight: .semibold))
                Text(L10n.text("conversion.saved"))
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundStyle(Color(red: 76/255, green: 155/255, blue: 103/255))
            .frame(width: 160, height: 48)
            .background(Color.white)
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(red: 76/255, green: 155/255, blue: 103/255), lineWidth: 1.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .allowsHitTesting(false)
        }
    }
    
    private var formatMenu: some View {
        Button {
            isFormatMenuOpen.toggle()
        } label: {
            HStack(spacing: 0) {
                Spacer()
                Text(viewModel.selectedTitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color(white: 0.12))
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(white: 0.12))
                    .padding(.trailing, 14)
            }
            .frame(width: 180, height: 48)
            .background(Color(red: 0.96, green: 0.84, blue: 0.36))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            if isFormatMenuOpen {
                formatMenuPanel
                    .offset(y: -56)
            }
        }
        .zIndex(1)
    }
    
    private var recommendedFormats: [FormatItem] {
        let available = viewModel.catalog.categories.flatMap(\.formats)
        let ids = FormatRecommendation.recommendedIDs(
            for: viewModel.items.map(\.sourceURL),
            available: available.map(\.id)
        )
        return ids.compactMap { id in available.first { $0.id == id } }
    }
    
    private var formatMenuPanel: some View {
        let recommendedIDs = Set(recommendedFormats.map(\.id))
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    if !recommendedFormats.isEmpty {
                        Text(L10n.text("conversion.recommended"))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color(white: 0.15))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.93, green: 0.80, blue: 0.30))
                        ForEach(recommendedFormats) { format in
                            formatMenuRow(format)
                                .id(format.id)
                        }
                    }
                    ForEach(viewModel.catalog.categories) { category in
                        let rest = category.formats.filter { !recommendedIDs.contains($0.id) }
                        if !rest.isEmpty {
                            Text(L10n.text(String.LocalizationValue(category.titleKey)))
                                .font(.system(size: 14, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                            ForEach(rest) { format in
                                formatMenuRow(format)
                                    .id(format.id)
                            }
                        }
                    }
                }
            }
            .onAppear {
                guard let id = viewModel.selectedFormatID else { return }
                DispatchQueue.main.async {
                    proxy.scrollTo(id, anchor: .center)
                }
            }
        }
        .frame(width: 190, height: 320)
        .background(Color(red: 0.96, green: 0.84, blue: 0.36))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 8)
    }
    
    private func formatMenuRow(_ format: FormatItem) -> some View {
        Button {
            viewModel.selectFormat(id: format.id)
            isFormatMenuOpen = false
        } label: {
            Text(format.title)
                .font(.system(size: 16))
                .foregroundStyle(Color(white: 0.12))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    format.id == viewModel.selectedFormatID
                        ? Color(red: 0.98, green: 0.90, blue: 0.62)
                        : Color.clear
                )
        }
        .buttonStyle(.plain)
    }
    
    private var showsPreviewLoading: Bool {
        if viewModel.isCropping {
            return viewModel.isPreviewUpdating && !viewModel.isCropDragging
        }
        let showingComparison =
            (viewModel.items.count == 1 && viewModel.selectedOutputFormat != nil && !viewModel.isComparePreviewDismissed)
            || viewModel.isShowingListPreview
        return showingComparison
            && viewModel.isPreviewUpdating
            && !isSliderEditing
    }
    
    private var previewLoadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.28)
            ProgressView()
                .controlSize(.large)
                .tint(.white)
        }
        .contentShape(Rectangle())
        .onTapGesture { }
    }
    
    
    
    private var sliderMenuBar: some View {
        HStack(spacing: 14) {
            Text(L10n.text(viewModel.selectedOutputFormat?.fileExtension == "png" ? "conversion.lossless" : "conversion.higherQuality"))
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.25))
            
            Slider(
                value: Binding(
                    get: { viewModel.compressionLevel },
                    set: { viewModel.setCompressionLevel($0) }
                ),
                in: 0...1,
                onEditingChanged: { editing in
                    isSliderEditing = editing
                }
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
    
    private var previewNavigationBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.hideComparePreview()
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color(white: 0.25))
                    .frame(width: 32, height: 28)
                    .background(Color(white: 0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.text("conversion.backToList"))
            
            Button {
                viewModel.showPreviousPreview()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(white: 0.25))
                    .frame(width: 32, height: 28)
                    .background(Color(white: 0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canShowPreviousPreview)
            .accessibilityLabel(L10n.text("conversion.previousImage"))
            
            Button {
                viewModel.showNextPreview()
                
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(white: 0.25))
                    .frame(width: 32, height: 28)
                    .background(Color(white: 0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canShowNexPreView)
            .accessibilityLabel(L10n.text("conversion.nextImage"))
            Spacer()

        }
    }
    
}
