//
//  AppComposer.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation


struct AppComposer {
    private let catalogLoader: FormatCatalogLoading
    init(catalogLoader: FormatCatalogLoading = BundleFormatCatalogLoader()) {
        self.catalogLoader = catalogLoader
    }
    func makeConversionViewModel() -> ConversionViewModel {
        ConversionViewModel(catalog: catalogLoader.load(),
                            converterFactory: ImageConverterFactory(),
                            batchConverter: BatchConverter(namer: OutputFileNamer()))
    }
    
    func makeToolSetupViewModel() -> ToolSetupViewModel {
        ToolSetupViewModel()
    }
}
