//
//  ImageIOConverterFactory.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct ImageConverterFactory: ImageConverterMaking {
    let routes: ConversionRouteTable

    func makeConverter(for outputFormat: ImageFormat) -> any FileConverter {
        ToolRouter(
            targetFormat: outputFormat,
            routes: routes,
            makeTool: { tool, format in
                switch tool {
                case .magick:
                    let magickURL = ExternalToolLocator().locate(ExternalToolCatalog.magick)
                        ?? URL(fileURLWithPath: "/opt/homebrew/bin/magick")
                    return MagicConverter(
                        magickURL: magickURL,
                        outputFormat: format,
                        supportedInputs: []
                    )
                }
            }
        )
    }
}
