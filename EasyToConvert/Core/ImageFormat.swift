//
//  OutputFormart.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/14.
//

import Foundation
import UniformTypeIdentifiers

struct ImageFormat: Hashable {
    let utType: UTType
    let fileExtension: String
}

extension ImageFormat {
    static func from(fileExtension: String) -> ImageFormat? {
        let ext = fileExtension.lowercased()
        guard let utType = UTType(filenameExtension: ext) else {
            return nil
        }
        return ImageFormat(utType: utType, fileExtension: ext)
    }
}
