import SwiftUI

struct ConversionProgressView: View {
    let viewModel: ConversionViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(viewModel.items) { item in
                        progressRow(item)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }

            if viewModel.isBatchFinished {
                Button {
                    viewModel.closeProgressDialog()
                } label: {
                    Text(L10n.text("conversion.close"))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 120, height: 36)
                        .background(Color(red: 0.27, green: 0.21, blue: 0.84))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .padding(.vertical, 16)
            }
        }
        .frame(width: 460, height: 420)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    private func progressRow(_ item: ConversionItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Text(item.sourceURL.lastPathComponent)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.15))
                    .lineLimit(1)
                Spacer(minLength: 8)
                statusText(for: item.status)
                if case .succeeded = item.status {
                    Button {
                        viewModel.revealOutput(for: item)
                    } label: {
                        Text(L10n.text("conversion.revealFile"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color(white: 0.2))
                            .padding(.horizontal, 10)
                            .frame(height: 26)
                            .background(Color(white: 0.96))
                            .overlay {
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color(white: 0.72), lineWidth: 1)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                }
            }
            ProgressView(value: item.progress)
                .progressViewStyle(.linear)
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color(white: 0.9))
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private func statusText(for status: ConversionStatus) -> some View {
        switch status {
        case .waiting:
            Text(L10n.text("conversion.queued"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        case .converting:
            Text(L10n.text("conversion.converting"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        case .succeeded:
            Text(L10n.text("conversion.saved"))
                .font(.system(size: 12))
                .foregroundStyle(.green)
        case .failed:
            Text(L10n.text("conversion.failed"))
                .font(.system(size: 12))
                .foregroundStyle(.red)
        }
    }
}
