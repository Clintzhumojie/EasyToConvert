//
//  ImageConverterMaking.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

protocol ImageConverterMaking {
    func makeConverter(for outputFormat: ImageFormat) -> any FileConverter 
}
