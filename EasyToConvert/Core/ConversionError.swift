//
//  ConversionError.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/14.
//

import Foundation

enum ConversionError: Error {
    case unsupportedFile
    case cannotRead
    case cannotWrite
    case outputFolderUnavailable
}
