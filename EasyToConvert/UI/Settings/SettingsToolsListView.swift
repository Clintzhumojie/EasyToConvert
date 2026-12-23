import SwiftUI

struct SettingsToolsListView: View {
    let viewModel: SettingsToolsViewModel

    var body: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.tools) { tool in
                toolRow(tool)
            }
        }
        .padding(.horizontal, 8)
        .task {
            await viewModel.refreshAll()
        }
    }

    private func toolRow(_ tool: ExternalTool) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(tool.displayName)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(nameColor(for: tool))
                statusText(for: tool)
            }

            Spacer()

            if viewModel.status(for: tool) == .available {
                Button(L10n.text("settings.tools.reveal")) {
                    viewModel.reveal(tool)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color(red: 0.29, green: 0.22, blue: 0.86))
            }

            Button(L10n.text("settings.tools.changeLocation")) {
                Task {
                    await viewModel.changeLocation(for: tool)
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color(red: 0.29, green: 0.22, blue: 0.86))
            .disabled(viewModel.status(for: tool) == .checking || viewModel.status(for: tool) == .installing)

            actionButton(for: tool)
        }
        .padding(.vertical, 12)
    }
    
    private func nameColor(for tool: ExternalTool) -> Color {
        switch viewModel.status(for: tool) {
        case .available:
            return .green
        case .unavailable, .broken:
            return .red
        case .checking, .installing:
            return .red
        }
    }

    @ViewBuilder
    private func statusText(for tool: ExternalTool) -> some View {
        switch viewModel.status(for: tool) {
        case .checking:
            HStack(spacing: 6) {
                ProgressView()
                    .controlSize(.small)
                Text(L10n.text("settings.tools.checking"))
            }
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
        case .installing:
            HStack(spacing: 6) {
                ProgressView()
                    .controlSize(.small)
                Text(L10n.text("settings.tools.installing"))
            }
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
        case .available:
            Text(L10n.text("settings.tools.available"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        case .unavailable:
            Text(L10n.text("settings.tools.unavailable"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        case .broken:
            Text(L10n.text("settings.tools.broken"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func actionButton(for tool: ExternalTool) -> some View {
        switch viewModel.status(for: tool) {
        case .checking, .installing:
            ProgressView()
                .controlSize(.small)
                .frame(width: 52)
        case .available:
            Text(L10n.text("settings.tools.available"))
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .frame(width: 52)
        case .unavailable:
            Button(L10n.text("settings.tools.install")) {
                Task {
                    await viewModel.install(tool)
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(.green)
            .frame(width: 52)
        case .broken:
            Button(L10n.text("settings.tools.reinstall")) {
                Task {
                    await viewModel.install(tool)
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(.green)
            .frame(width: 52)
        }
    }
}
