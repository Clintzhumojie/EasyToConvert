//
//  FileConverter.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/14.
//

import Foundation
import ImageIO
import UniformTypeIdentifiers

struct ImageIOConverter: FileConverter {
    let outputFormat: ImageFormat
    let supportedInputs: [ImageFormat]
    
    func canConvert(_ source: URL) -> Bool {
        guard let type = UTType(filenameExtension: source.pathExtension),
              type.conforms(to: .image)
        
        else {
            return false
        }
        if supportedInputs.isEmpty {
            return true
        }
        
        return supportedInputs.contains{type.conforms(to: $0.utType)}
    }
    
    func convert(_ source: URL,
                 to destination: URL,
                 options: ConversionOptions) async throws -> URL {
        
        
        guard canConvert(source) else {
            throw ConversionError.unsupportedFile
        }
        
        guard let imageSource = CGImageSourceCreateWithURL(source as CFURL, nil) else {
            throw ConversionError.cannotRead
        }
        
        guard let imageDestination = CGImageDestinationCreateWithURL(destination as CFURL,
                                                                     outputFormat.utType.identifier as CFString,
                                                                     1,
                                                                     nil) else {
            throw ConversionError.cannotWrite
        }
        
        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: options.qulity
        ]
        CGImageDestinationAddImageFromSource(imageDestination,
                                             imageSource,
                                             0,
                                             properties as CFDictionary)
        guard CGImageDestinationFinalize(imageDestination) else {
            throw ConversionError.cannotWrite
        }
        return destination
        
    }
}
