//
//  ImageFileAccess.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation
import UniformTypeIdentifiers

enum ImageFileAccess {
    static func isImage(_ url: URL) -> Bool {
        guard let type = UTType(filenameExtension: url.pathExtension) else {
            return false
        }
        return type.conforms(to: .image)
    }
}
