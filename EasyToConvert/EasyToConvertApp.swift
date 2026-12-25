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
    @State private var languageSettings:LanguageSettings = LanguageSettings()
    @State private var settingsToolsViewModel = SettingsToolsViewModel()
    
    init() {
        self.composer =  AppComposer()
        _toolSetupViewModel = State(initialValue: self.composer.makeToolSetupViewModel())
        _conversionViewModel = State(initialValue: self.composer.makeConversionViewModel())
    }
    

    var body: some Scene {
        WindowGroup {
            ConversionView(viewModel: conversionViewModel)
                .environment(languageSettings)
                .id(languageSettings.selection)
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
        .defaultSize(width: 680, height: 740)
        
        Window(L10n.text("settings.title"), id: "settings") {
            SettingsView(toolsViewModel: settingsToolsViewModel)
                .environment(languageSettings)
                .id(languageSettings.selection)
        }
        .defaultSize(width: 680, height: 740)
        .restorationBehavior(.disabled)
    }
}

