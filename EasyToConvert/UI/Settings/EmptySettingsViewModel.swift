//
//  EmptySettingsViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import Foundation
import Observation

struct SettingsSection: Identifiable {
    let id: String
    let title: String
}

@Observable
final class EmptySettingsViewModel {
    var isToolsExpanded = false
    var isPerformanceExpanded = false

    var hint: String {
        L10n.text("settings.addFilesHint")
    }

    var sections: [SettingsSection] {
        [
            SettingsSection(id: "filesAndSaving", title: L10n.text("settings.filesAndSaving")),
            SettingsSection(id: "performance", title: L10n.text("settings.performance")),
            SettingsSection(id: "application", title: L10n.text("settings.application")),
            SettingsSection(id: "tools", title: L10n.text("settings.Tools"))
        ]
    }

    func toggleTools() {
        isToolsExpanded.toggle()
    }
    
    func togglePerformance() {
        isPerformanceExpanded.toggle()
    }
}
