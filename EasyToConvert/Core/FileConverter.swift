import Foundation

typealias ConversionProgressHandler = @Sendable (Double) -> Void

protocol FileConverter {
    func canConvert(_ source:URL) -> Bool
    func convert(_ source: URL, to destination: URL, options: ConversionOptions) async throws -> URL
    func convert(
        _ source: URL,
        to destination: URL,
        options: ConversionOptions,
        progress: @escaping ConversionProgressHandler
    ) async throws -> URL
}

extension FileConverter {
    func convert(
        _ source: URL,
        to destination: URL,
        options: ConversionOptions,
        progress: @escaping ConversionProgressHandler
    ) async throws -> URL {
        let output = try await convert(source, to: destination, options: options)
        progress(1)
        return output
    }
}
