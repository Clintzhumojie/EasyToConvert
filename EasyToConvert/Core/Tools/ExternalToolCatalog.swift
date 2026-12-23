import Foundation

enum ExternalToolCatalog {
    private static let file = BundleToolCatalogLoader().load()

    static var requiredAtLaunch: [ExternalTool] {
        file.requiredAtLaunch.compactMap { file.tool(id: $0) }
    }

    static var settingsTools: [ExternalTool] {
        file.settingsTools.compactMap { file.tool(id: $0) }
    }

    static var magick: ExternalTool {
        if let tool = file.tool(id: "magick") {
            return tool
        }
        return ExternalTool(
            id: "magick",
            displayName: "ImageMagick",
            verifyArguments: ["--version"],
            expectedOutput: "ImageMagick",
            candidatePaths: [],
            managedExecutableRelativePath: "magick",
            downloads: []
        )
    }
}
