import Foundation

struct ToolCatalogFile: Decodable {
    let requiredAtLaunch: [String]
    let settingsTools: [String]
    let tools: [ExternalTool]

    func tool(id: String) -> ExternalTool? {
        tools.first { $0.id == id }
    }
}
