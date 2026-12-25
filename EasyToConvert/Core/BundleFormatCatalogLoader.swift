//
//  BundleFormatCatalogLoader.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct BundleFormatCatalogLoader: FormatCatalogLoading {
    func load() -> LoadedFormatConfiguration {
        guard let url = Bundle.main.url(forResource: "FormatCatalog", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            preconditionFailure("找不到 FormatCatalog.json")
        }

        do {
            let file = try JSONDecoder().decode(FormatCatalogFile.self, from: data)
            return try FormatConfigurationBuilder.build(file)
        } catch {
            preconditionFailure("FormatCatalog.json 配置错误：\(error)")
        }
    }
}
