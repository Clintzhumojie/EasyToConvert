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
    private let converterFactory: ImageConverterMaking
    private let batchConverter: BatchConverter
    private(set) var compressionLevel = 0.0
    private(set) var isCompressionCustomized = false
    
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
    }
    
    func resetCompression() {
        compressionLevel = 0
        isCompressionCustomized = false
    }
    
    func selectFormat(id: String) {
        selectedFormatID = id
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
}
