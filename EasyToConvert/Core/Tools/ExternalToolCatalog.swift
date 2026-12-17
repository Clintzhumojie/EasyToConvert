//
//  ExternalToolCatalog.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/17.
//

import Foundation

enum ExternalToolCatalog {
    static let requiredAtLaunch: [ExternalTool] = [magick]
    static let magick = ExternalTool(
        id: "magick",
        displayName: "ImageMagick",
        verifyArguments: ["--version"],
        expectedOutput: "ImageMagick",
        candidatePaths: [
            "/opt/homebrew/bin/magick",
            "/usr/local/bin/magick",
            "/opt/local/bin/magick"
        ],
        managedExecutableRelativePath: "bin/magick",
        downloads: [
            ToolDownload(
                architecture: "arm64",
                asset: "ImageMagick-7.1.2-38-portable-Q16-HDRI-macos-arm64.tar.xz",
                sha256: "e7bcde9fc52c46c9e18880a0ce57b00d5970b54ad5190d2725fcab338b7038b5"
            )
        ]
    )
}
