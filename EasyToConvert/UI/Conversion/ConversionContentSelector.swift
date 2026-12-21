//
//  ConversionContentSelector.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI

struct ConversionContentSelector {
    private let providers: [any ConversionContentProviding]
    
    init(providers: [any ConversionContentProviding] = [
        ImageCropConversionContent(),
        ImageComparisonConversionContent(),
        FileListConversionContent(),
        EmptyConversionContent()
    ]) {
        self.providers = providers
    }
    
    func content(for viewModel: ConversionViewModel) -> AnyView {
        for provider in providers where provider.canPresent(viewModel) {
            return provider.makeView(viewModel)
        }
        return AnyView(EmptyView())
    }
}
