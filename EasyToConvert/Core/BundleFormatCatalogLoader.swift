//
//  BundleFormatCatalogLoader.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct BundleFormatCatalogLoader: FormatCatalogLoading {
    func load() -> FormatCatalog {
        guard let url = Bundle.main.url(forResource: "FormatCatalog", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(FormatCatalog.self, from: data)
        else {
            return FormatCatalog(categories: [])
        }
        return catalog
    }
}
