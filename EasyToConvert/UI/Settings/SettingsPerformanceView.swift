import SwiftUI

struct SettingsPerformanceView: View {
    let viewModel: SettingsPerformanceViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.text("settings.performance.maxConcurrent"))
                    .font(.system(size: 15))
                    .foregroundStyle(Color(white: 0.15))
                HStack(spacing: 12) {
                    Slider(
                        value: concurrentBinding,
                        in: viewModel.config.concurrentConversion.sliderRange,
                        step: viewModel.config.concurrentConversion.sliderStep
                    )
                    .tint(Color(red: 0.29, green: 0.22, blue: 0.86))
                    Text(verbatim: "\(viewModel.maxConcurrent)")
                        .font(.system(size: 15))
                        .frame(minWidth: 24, alignment: .trailing)
                }
                Text(viewModel.concurrentCaption)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(white: 0.55))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.text("settings.performance.maxMemory"))
                    .font(.system(size: 15))
                    .foregroundStyle(Color(white: 0.15))
                HStack(spacing: 12) {
                    Slider(
                        value: memoryBinding,
                        in: viewModel.config.inMemoryFileSizeMB.sliderRange,
                        step: viewModel.config.inMemoryFileSizeMB.sliderStep
                    )
                    .tint(Color(red: 0.29, green: 0.22, blue: 0.86))
                    Text(verbatim: "\(viewModel.maxMemoryMB) MB")
                        .font(.system(size: 15))
                        .frame(minWidth: 64, alignment: .trailing)
                    Button(L10n.text("settings.performance.reset")) {
                        viewModel.resetMemoryLimit()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.2))
                }
                Text(viewModel.memoryHint)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(white: 0.55))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 18)
    }

    private var concurrentBinding: Binding<Double> {
        Binding(
            get: { Double(viewModel.maxConcurrent) },
            set: { viewModel.setMaxConcurrent(Int($0.rounded())) }
        )
    }

    private var memoryBinding: Binding<Double> {
        Binding(
            get: { Double(viewModel.maxMemoryMB) },
            set: { viewModel.setMaxMemoryMB(Int($0.rounded())) }
        )
    }
}
