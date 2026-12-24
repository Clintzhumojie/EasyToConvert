import SwiftUI
import AppKit

struct EmptySettingsContent: ContentProviding {
    private let viewModel: EmptySettingsViewModel
    private let toolsViewModel: SettingsToolsViewModel
    private let performanceViewModel: SettingsPerformanceViewModel

    init(
        viewModel: EmptySettingsViewModel,
        toolsViewModel: SettingsToolsViewModel,
        performanceViewModel: SettingsPerformanceViewModel
    ) {
        self.viewModel = viewModel
        self.toolsViewModel = toolsViewModel
        self.performanceViewModel = performanceViewModel
    }

    func canPresent() -> Bool {
        true
    }

    func makeView() -> AnyView {
        AnyView(
            EmptySettingsContentView(
                viewModel: viewModel,
                toolsViewModel: toolsViewModel,
                performanceViewModel: performanceViewModel
            )
        )
    }
}

private struct EmptySettingsContentView: View {
    let viewModel: EmptySettingsViewModel
    let toolsViewModel: SettingsToolsViewModel
    let performanceViewModel: SettingsPerformanceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(viewModel.hint)
                .font(.system(size: 15))
                .foregroundStyle(Color(white: 0.45))
                .padding(.horizontal, 28)
                .padding(.top, 24)
            VStack(spacing: 14) {
                ForEach(viewModel.sections) { section in
                    VStack(spacing: 0) {
                        sectionRow(section)
                        if section.id == "performance", viewModel.isPerformanceExpanded {
                            SettingsPerformanceView(viewModel: performanceViewModel)
                        }
                        if section.id == "tools", viewModel.isToolsExpanded {
                            SettingsToolsListView(viewModel: toolsViewModel)
                                .padding(.horizontal, 10)
                                .padding(.bottom, 6)
                        }
                    }
                    .background {
                        if isExpanded(section) {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(white: 0.88), lineWidth: 1)
                        }
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            Spacer()
        }
    }

    private func isExpanded(_ section: SettingsSection) -> Bool {
        if section.id == "tools" {
            return viewModel.isToolsExpanded
        }
        if section.id == "performance" {
            return viewModel.isPerformanceExpanded
        }
        return false
    }

    private func sectionRow(_ section: SettingsSection) -> some View {
        Button {
            if section.id == "tools" {
                viewModel.toggleTools()
            } else if section.id == "performance" {
                viewModel.togglePerformance()
            }
        } label: {
            HStack {
                Text(section.title)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(white: 0.15))
                Spacer()
                Image(systemName: isExpanded(section) ? "chevron.up" : "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color(white: 0.25))
            }
            .padding(.horizontal, 18)
            .frame(height: 52)
            .background {
                if !isExpanded(section) {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(white: 0.88), lineWidth: 1)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
