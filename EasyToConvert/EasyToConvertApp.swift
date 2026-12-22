//
//  HowToConvertApp.swift
//  HowToConvert
//
//  Created by clint on 2026/12/14.
//

import SwiftUI

@main
struct EasyToConvertApp: App {
    private let composer: AppComposer
    @State private var showToolSetup = false
    @State private var toolSetupViewModel: ToolSetupViewModel
    @State private var conversionViewModel: ConversionViewModel
    
    init() {
        self.composer =  AppComposer()
        _toolSetupViewModel = State(initialValue: self.composer.makeToolSetupViewModel())
        _conversionViewModel = State(initialValue: self.composer.makeConversionViewModel())

    }

    var body: some Scene {
        WindowGroup {
            ConversionView(viewModel: conversionViewModel)
                .sheet(isPresented: $showToolSetup) {
                    ToolSetupView(viewModel: toolSetupViewModel) {
                        showToolSetup = false
                    }
                }
                .task {
                    if ToolSetupStore().isRequired() {
                        showToolSetup = true
                    }
                }
        }
    }
}
