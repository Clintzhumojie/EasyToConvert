//
//  FormatCatalog.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct FormatCatalog: Decodable {
    let categories: [FormatCategory]
    
    func item(id: String) -> FormatItem? {
        categories.flatMap(\.formats).first { $0.id == id}
    }
}

struct FormatCategory: Decodable, Identifiable {
    let id: String
    let titleKey: String
    let formats: [FormatItem]
}

struct FormatItem: Decodable, Identifiable, Hashable {
    let id: String
    let title: String
}
