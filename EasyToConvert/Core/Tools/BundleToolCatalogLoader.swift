import Foundation

struct BundleToolCatalogLoader {
    func load() -> ToolCatalogFile {
        guard let url = Bundle.main.url(forResource: "ToolCatalog", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(ToolCatalogFile.self, from: data)
        else {
            return ToolCatalogFile(requiredAtLaunch: [], settingsTools: [], tools: [])
        }
        return catalog
    }
}
