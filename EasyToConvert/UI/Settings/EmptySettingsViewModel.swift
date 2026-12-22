//
//  EmptySettingsViewModel.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import Foundation
import Observation

@Observable
final class EmptySettingsViewModel {
    var hint: String {
        L10n.text("settings.addFilesHint")
    }
    
    var sectionTitles: [String] {
        [
            L10n.text("settings.filesAndSaving"),
            L10n.text("settings.performance"),
            L10n.text("settings.application"),
            L10n.text("settings.Tools")
        ]
    }
}
