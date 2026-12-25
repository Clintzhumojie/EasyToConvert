//
//  SettingsView.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/22.
//

import SwiftUI
import AppKit

struct SettingsView: View {
    @State private var emptySettingsViewModel = EmptySettingsViewModel()
    @State private var performanceViewModel = SettingsPerformanceViewModel()
    let toolsViewModel: SettingsToolsViewModel
    @Environment(LanguageSettings.self) private var languageSettings
    @Environment(\.dismiss) private var dismiss


    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ContentSelector(providers: [
                EmptySettingsContent(viewModel: emptySettingsViewModel,
                                     toolsViewModel: toolsViewModel,
                                    performanceViewModel: performanceViewModel)
            ])
            .content()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            bottomBar
            
        }
        .background(SettingsWindowSizeReset())

    }
    
    private var bottomBar: some View {
           HStack(spacing: 10) {
               Image(systemName: "character")
                   .font(.system(size: 16, weight: .medium))
                   .foregroundStyle(.primary)
               Picker(String(""), selection: languageBinding) {
                   ForEach(AppLanguage.allCases) { language in
                       Text(language.menuTitle).tag(language)
                   }
               }
               .pickerStyle(.menu)
               .labelsHidden()
               .frame(width: 150)
               Button {
               } label: {
                   Image(systemName: "circle.lefthalf.filled")
                       .font(.system(size: 16))
                       .foregroundStyle(.primary)
               }
               .buttonStyle(.plain)
               .help(L10n.text("settings.changeAppearance"))
               Button {
               } label: {
                   Text(L10n.text("settings.reportProblem"))
                       .font(.system(size: 14))
                       .foregroundStyle(.primary)
               }
               .buttonStyle(.plain)
               Spacer()
               Button {
               } label: {
                   Text(L10n.text("settings.clearAll"))
                       .font(.system(size: 14, weight: .medium))
                       .foregroundStyle(Color(red: 0.85, green: 0.62, blue: 0.05))
                       .padding(.horizontal, 16)
                       .frame(height: 36)
                       .overlay(
                           RoundedRectangle(cornerRadius: 8)
                               .stroke(Color(red: 0.93, green: 0.75, blue: 0.15), lineWidth: 1)
                       )
               }
               .buttonStyle(.plain)
               Button {
                   dismiss()
               } label: {
                   Text(L10n.text("settings.done"))
                       .font(.system(size: 14, weight: .medium))
                       .foregroundStyle(.white)
                       .padding(.horizontal, 18)
                       .frame(height: 36)
                       .background(Color(red: 0.29, green: 0.22, blue: 0.86))
                       .clipShape(RoundedRectangle(cornerRadius: 8))
               }
               .buttonStyle(.plain)
           }
           .padding(.horizontal, 18)
           .padding(.vertical, 12)
       }

    
    private var languageBinding: Binding<AppLanguage> {
        Binding(get: { languageSettings.selection },
                set: {languageSettings.select($0)})
    }
    private struct SettingsWindowSizeReset: NSViewRepresentable {
        func makeNSView(context: Context) -> NSView {
            let view = NSView()
            DispatchQueue.main.async {
                guard let window = view.window else { return }
                context.coordinator.observe(window)
            }
            return view
        }

        func updateNSView(_ nsView: NSView, context: Context) {}

        func makeCoordinator() -> Coordinator { Coordinator() }

        final class Coordinator {
            private var token: NSObjectProtocol?

            func observe(_ window: NSWindow) {
                guard token == nil else { return }
                token = NotificationCenter.default.addObserver(
                    forName: NSWindow.willCloseNotification,
                    object: window,
                    queue: .main
                ) { note in
                    guard let window = note.object as? NSWindow else { return }
                    var frame = window.frame
                    let width: CGFloat = 680
                    let height: CGFloat = 740
                    frame.origin.y += frame.size.height - height
                    frame.size = NSSize(width: width, height: height)
                    window.setFrame(frame, display: false)
                }
            }
        }
    }
}
