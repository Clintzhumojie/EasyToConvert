//
//  FileConverter.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/14.
//

import Foundation

protocol FileConverter {
    func canConvert(_ source:URL) -> Bool
    func convert(_ source: URL, to destination: URL, options: ConversionOptions) async throws -> URL
}
