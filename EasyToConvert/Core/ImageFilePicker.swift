//
//  ImageFilePicker.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import UniformTypeIdentifiers
import AppKit

enum ImageFilePicker {
    static func pickImages() -> [URL] {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.image]
        guard panel.runModal() == .OK else {
            return []
        }
        return panel.urls
    }
}
