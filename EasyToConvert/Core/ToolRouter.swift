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
        try await convert(source, to: destination, options: options, progress: { _ in })
    }

    func convert(
        _ source: URL,
        to destination: URL,
        options: ConversionOptions,
        progress: @escaping ConversionProgressHandler
    ) async throws -> URL {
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
            options: options,
            progress: progress
        )
    }
}
