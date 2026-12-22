//
//  ConversionContentProviding.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import Foundation
import SwiftUI

protocol ContentProviding {
    func canPresent() -> Bool
    func makeView() -> AnyView
}
