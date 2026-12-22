import SwiftUI

struct IcoSizeBar: View {
    let viewModel: ConversionViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L10n.text("conversion.icoSize"))
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.25))

            Menu {
                ForEach(IcoSize.allCases) { size in
                    Button(size.title) {
                        viewModel.selectIcoSize(size)
                    }
                }
            } label: {
                HStack {
                    Text(viewModel.selectedIcoSize.title)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(white: 0.15))
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(white: 0.25))
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(red: 0.45, green: 0.40, blue: 0.85), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
        }
    }
}
