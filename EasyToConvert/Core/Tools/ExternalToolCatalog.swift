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
        managedExecutableRelativePath: "magick",
        downloads: [
            ToolDownload(
                architecture: "arm64",
                asset: "ImageMagick-7.1.2-38-portable-Q16-HDRI-macos-arm64.tar.xz",
                sha256: "e7bcde9fc52c46c9e18880a0ce57b00d5970b54ad5190d2725fcab338b7038b5"
            ),
            ToolDownload(
                architecture: "x86_64",
                asset: "magick-7.1.2-35-mac_x86_64.tar.gz",
                sha256: "7e2b211cffb2f91e927ddb787c39159a57be1f04f5f740bf6df535f9d2ed05ff",
                url: URL(string: "https://raw.githubusercontent.com/Clintzhumojie/easytoconvert-tools/main/magick-7.1.2-35-mac_x86_64.tar.gz")
            )
        ]
    )
}
