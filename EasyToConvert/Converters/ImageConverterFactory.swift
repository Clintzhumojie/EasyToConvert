//
//  ImageIOConverterFactory.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct ImageConverterFactory: ImageConverterMaking {
    func makeConverter(for outputFormat: ImageFormat) -> any FileConverter {
        let magickURL = ExternalToolLocator().locate(ExternalToolCatalog.magick)
            ?? URL(fileURLWithPath: "/opt/homebrew/bin/magick")
        return MagicConverter(
            magickURL: magickURL,
            outputFormat: outputFormat,
            supportedInputs: []
        )
    }
}
