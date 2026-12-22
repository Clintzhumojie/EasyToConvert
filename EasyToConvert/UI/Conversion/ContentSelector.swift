//
//  ConversionContentSelector.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI

struct ContentSelector {
    private let providers: [any ContentProviding]
    
    init(providers: [any ContentProviding]) {
        self.providers = providers
    }
    
    func content() -> AnyView {
        for provider in providers where provider.canPresent() {
            return provider.makeView()
        }
        return AnyView(EmptyView())
    }
}
