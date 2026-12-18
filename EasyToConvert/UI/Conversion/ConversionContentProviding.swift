//
//  ConversionContentProviding.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import Foundation
import SwiftUI

protocol ConversionContentProviding {
    func canPresent(_ viewModel: ConversionViewModel) -> Bool
    func makeView(_ viewModel: ConversionViewModel) -> AnyView
}
