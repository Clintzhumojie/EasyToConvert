//
//  ConversionViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation
import Observation
import CoreGraphics

@Observable
final class ConversionViewModel {
    let catalog: FormatCatalog
    private(set) var selectedFormatID: String?
    private(set) var items: [ConversionItem] = []
    private(set) var compressionLevel = 0.0
    private(set) var isCompressionCustomized = false
    private(set) var previewURL: URL?
    private(set) var isPreviewUpdating = true
    private let converterFactory: ImageConverterMaking
    private let batchConverter: BatchConverter
    private var previewGeneration = 0
    private var hasManualFormatChoice = false
    private var manualFormatInputKey: String?
    private(set) var isShowingListPreview = false
    private(set) var listPreviewIndex = 0
    private(set) var isCropping = false
    private(set) var isCropDragging = false
    private(set) var cropRect: CropRect?
    private(set) var cropPixelSize = CGSize.zero
    private(set) var cropAspect: CropAspect = .free
    private(set) var isCropApplied = false
    private(set) var selectedIcoSize: IcoSize = .standard
    
    
    init(
        catalog: FormatCatalog,
        converterFactory: ImageConverterMaking,
        batchConverter: BatchConverter
    ) {
        self.catalog = catalog
        self.converterFactory = converterFactory
        self.batchConverter = batchConverter
    }
    
    var previewItem: ConversionItem? {
        if isShowingListPreview, items.indices.contains(listPreviewIndex) {
            return items[listPreviewIndex]
        }
        return items.first
    }
    
    var canShowPreviousPreview: Bool {
        isShowingListPreview && listPreviewIndex > 0
    }
    
    var canShowNexPreView: Bool {
        isShowingListPreview && listPreviewIndex < items.count-1
    }
    
    var canStartConversion: Bool {
        !items.isEmpty && selectedOutputFormat != nil
    }
    
    func setCompressionLevel(_ value: Double) {
        self.compressionLevel = min(max(value,0), 1)
        isCompressionCustomized = true
        isPreviewUpdating = true
        
    }
    
    func resetCompression() {
        compressionLevel = 0
        isCompressionCustomized = false
        isPreviewUpdating = true
    }
    
    func selectFormat(id: String) {
        selectedFormatID = id
        hasManualFormatChoice = true
        manualFormatInputKey = FormatRecommendation.inputKey(for: items.map(\.sourceURL))
        isPreviewUpdating = true
    }
    
    func selectIcoSize(_ size: IcoSize) {
        guard selectedIcoSize != size else { return }
        selectedIcoSize = size
        previewURL = nil
        isPreviewUpdating = true
    }
    
    var selectedTitle: String {
        guard let id = selectedFormatID,
              let item = catalog.item(id: id) else {
            return L10n.text("conversion.selectFormat")
        }
        return item.title
    }
    
    var selectedOutputFormat: ImageFormat? {
        guard let id = selectedFormatID else {
            return nil
        }
        return ImageFormat.from(fileExtension: id)
    }
    
    func addFiles(_ urls: [URL]) {
        for url in urls where ImageFileAccess.isImage(url) {
            if items.contains(where: { $0.sourceURL == url }) {
                continue
            }
            items.append(ConversionItem(sourceURL:url))
        }
        applyRecommendedFormatIfNeeded()
    }
    
    func clearFiles() {
        items.removeAll()
        isShowingListPreview = false
        listPreviewIndex = 0
        isCropping = false
        isCropDragging = false
        cropRect = nil
        cropPixelSize = .zero
        cropAspect = .free
        isCropApplied = false
        previewURL = nil
        isPreviewUpdating = false
        previewGeneration += 1
    }
    
    private func applyRecommendedFormatIfNeeded() {
        guard !items.isEmpty else { return }
        let key = FormatRecommendation.inputKey(for: items.map(\.sourceURL))
        if hasManualFormatChoice {
            if manualFormatInputKey == "" || manualFormatInputKey == key {
                manualFormatInputKey = key
                return
            }
            hasManualFormatChoice = false
            manualFormatInputKey = nil
        }
        let available = catalog.categories.flatMap(\.formats).map(\.id)
        guard let recommended = FormatRecommendation.recommendedIDs(
            for: items.map(\.sourceURL),
            available: available
        ).first else {
            return
        }
        if selectedFormatID != recommended {
            selectedFormatID = recommended
            isPreviewUpdating = true
        }
    }
    
    func convert(to outputFolder: URL?) async {
        guard let format = selectedOutputFormat, !items.isEmpty else {
            return
        }
        let converter = converterFactory.makeConverter(for: format)
        items = await batchConverter.convert(items: items,
                                             converter: converter,
                                             outputFolder: outputFolder,
                                             format: format,
                                             options: conversionOptions())

    }
    
    func updatePreview() async {
        previewGeneration += 1
        let generation = previewGeneration
        
        guard items.count == 1 || isShowingListPreview,
              let source = previewItem?.sourceURL,
              let format = selectedOutputFormat else {
            previewURL = nil
            isPreviewUpdating = false
            return
        }
        
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("EasyToConvertPreview", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let destination = folder.appendingPathComponent("preview-\(generation).\(format.fileExtension)")
        
        let converter = converterFactory.makeConverter(for: format)
        
        let options = conversionOptions()
        
        do {
            let output = try await converter.convert(source, to: destination, options: options)
            guard generation == previewGeneration else { return }
            previewURL = output
            isPreviewUpdating = false
        } catch {
            guard generation == previewGeneration else { return }
            previewURL = nil
            isPreviewUpdating = false
        }
    }
    
    func removeFiles(id: UUID) {
        items.removeAll {$0.id == id}
        previewURL = nil
        previewGeneration += 1
        isPreviewUpdating = items.count == 1
    }
    
    func showComparePreview() {
        guard items.count > 1, selectedOutputFormat != nil else {
            return
        }
        listPreviewIndex = 0
        isShowingListPreview = true
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func hideComparePreview() {
        isShowingListPreview = false
        previewURL = nil
        isPreviewUpdating = false
        previewGeneration += 1
    }
    
    func showPreviousPreview() {
        guard canShowPreviousPreview else {
            return
        }
        listPreviewIndex -= 1
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func showNextPreview() {
        guard canShowNexPreView else {
            return
        }
        
        listPreviewIndex += 1
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func beginCrop() {
        guard previewItem != nil, selectedOutputFormat != nil else {
            return
        }
        isCropping = true
        isCropDragging = false
        if cropRect == nil, cropPixelSize.width > 0, cropPixelSize.height > 0 {
            cropRect = CropRect(x: 0, y: 0, width: cropPixelSize.width, height: cropPixelSize.height)
        }
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func setCropPixelSize(_ size: CGSize) {
        cropPixelSize = size
        if cropRect == nil, size.width > 0, size.height > 0 {
            cropRect = CropRect(x: 0, y: 0, width: size.width, height: size.height)
        }
    }
    
    func updateCropRect(_ rect: CropRect) {
        cropRect = rect
        isCropDragging = true
        isPreviewUpdating = true
    }
    
    func finishCropDrag() {
        isCropDragging = false
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func selectCropAspect(_ aspect: CropAspect) {
        if selectedOutputFormat?.fileExtension == "gif" {
            cropAspect = .free
            return
        }
        cropAspect = aspect
        guard let ratio = aspect.ratio, let rect = cropRect else {
            isCropDragging = false
            isPreviewUpdating = true
            return
        }
        cropRect = fitted(rect, ratio: ratio)
        isCropDragging = false
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func finishCrop() {
        isCropping = false
        isCropDragging = false
        isCropApplied = cropRect != nil
        previewURL = nil
        isPreviewUpdating = true
    }
    
    
    func resetCrop() {
        cropAspect = .free
        guard cropPixelSize.width > 0, cropPixelSize.height > 0 else { return }
        let full = CropRect(x: 0, y: 0, width: cropPixelSize.width, height: cropPixelSize.height)
        if cropRect == full, previewURL != nil {
            isCropDragging = false
            isPreviewUpdating = false
            return
        }
        cropRect = full
        isCropDragging = false
        previewURL = nil
        isPreviewUpdating = true
    }
    
    func setCropNumber(_ field: CropField, _ value: Double) {
        guard var rect = cropRect else { return }
        let imageW = Double(cropPixelSize.width)
        let imageH = Double(cropPixelSize.height)
        let ratio = cropAspect.ratio
        switch field {
        case .x:
            rect.x = min(max(value, 0), max(imageW - rect.width, 0))
        case .y:
            rect.y = min(max(value, 0), max(imageH - rect.height, 0))
        case .width:
            var width = min(max(value, 1), max(imageW - rect.x, 1))
            var height = rect.height
            if let ratio {
                height = width / ratio
                if rect.y + height > imageH {
                    height = max(imageH - rect.y, 1)
                    width = height * ratio
                }
            }
            rect.width = width
            rect.height = height
        case .height:
            var height = min(max(value, 1), max(imageH - rect.y, 1))
            var width = rect.width
            if let ratio {
                width = height * ratio
                if rect.x + width > imageW {
                    width = max(imageW - rect.x, 1)
                    height = width / ratio
                }
            }
            rect.width = width
            rect.height = height
        }
        cropRect = rect
        isCropDragging = false
        previewURL = nil
        isPreviewUpdating = true
    }
    
    private func conversionOptions() -> ConversionOptions {
        let usesCompression = selectedOutputFormat?.fileExtension != "bmp"
            && selectedOutputFormat?.fileExtension != "pcx"
        
        var options = ConversionOptions(
            qulity: 0.9,
            compression: usesCompression
                ? CompressionSetting(
                    strength: compressionLevel,
                    isCustomized: isCompressionCustomized
                )
                : .unchanged
        )
        if isCropping || isCropApplied {
            options.crop = cropRect
        }
        options.icoSize = selectedIcoSize
        return options
    }
    
    private func fitted(_ rect: CropRect, ratio: Double) -> CropRect {
        let imageW = Double(cropPixelSize.width)
        let imageH = Double(cropPixelSize.height)
        var height = imageH
        var width = height * ratio
        if width > imageW {
            width = imageW
            height = width / ratio
        }
        let x = max((imageW - width) / 2, 0)
        let y = max((imageH - height) / 2, 0)
        return CropRect(x: x, y: y, width: width, height: height)
    }
}
