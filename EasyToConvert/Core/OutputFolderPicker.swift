//
//  OutputFolderPicker.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import AppKit

enum OutputFolderPicker {
    static func pickFolder() -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK else {
            return nil
        }
        return panel.url
    }
}
