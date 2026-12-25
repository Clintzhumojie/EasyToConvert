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
        let loaded = catalogLoader.load()
        return ConversionViewModel(
            catalog: loaded.catalog,
            converterFactory: ImageConverterFactory(routes: loaded.routes),
            batchConverter: BatchConverter(namer: OutputFileNamer())
        )
    }

    func makeToolSetupViewModel() -> ToolSetupViewModel {
        ToolSetupViewModel()
    }
}
