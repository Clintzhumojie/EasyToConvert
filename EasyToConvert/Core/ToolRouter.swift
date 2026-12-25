import Foundation

struct ToolRouter: FileConverter {
    let targetFormat: ImageFormat
    let routes: ConversionRouteTable
    let makeTool: (ConversionToolID, ImageFormat) -> any FileConverter

    func canConvert(_ source: URL) -> Bool {
        routes.steps(
            sourceExtension: source.pathExtension,
            targetExtension: targetFormat.fileExtension
        ) != nil
    }

    func convert(_ source: URL, to destination: URL, options: ConversionOptions) async throws -> URL {
        // 去路由表ConversionRouteTable 看是不是有匹配的转换链
        guard let steps = routes.steps(
            sourceExtension: source.pathExtension,
            targetExtension: targetFormat.fileExtension
        ) else {
            throw ConversionError.unsupportedFile
        }
        
        let chainSteps = steps.map { step in
            ConversionChainStep(
                converter: makeTool(step.tool, targetFormat),
                outputExtension: step.outputExtension
            )
        }
        return try await ConversionChain(steps: chainSteps).convert(
            source,
            to: destination,
            options: options
        )
    }
}
