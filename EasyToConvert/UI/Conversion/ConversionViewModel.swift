//
//  ConversionViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation
import Observation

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
    
    init(
        catalog: FormatCatalog,
        converterFactory: ImageConverterMaking,
        batchConverter: BatchConverter
    ) {
        self.catalog = catalog
        self.converterFactory = converterFactory
        self.batchConverter = batchConverter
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
                                             options: ConversionOptions(qulity: 0.9, compression: CompressionSetting(
                                                strength: compressionLevel,
                                                isCustomized: isCompressionCustomized
                                             )))
    }
    
    func updatePreview() async {
        previewGeneration += 1
        let generation = previewGeneration

        guard items.count == 1,
              let source = items.first?.sourceURL,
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
        let options = ConversionOptions(
            qulity: 0.9,
            compression: CompressionSetting(
                strength: compressionLevel,
                isCustomized: isCompressionCustomized
            )
        )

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
}
