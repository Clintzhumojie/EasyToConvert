//
//  ImageComparisonConversionContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI
import AppKit

struct ImageComparisonConversionContent: ConversionContentProviding {
    func canPresent(_ viewModel: ConversionViewModel) -> Bool {
        viewModel.items.count == 1 && viewModel.selectedOutputFormat != nil
    }
    
    func makeView(_ viewModel: ConversionViewModel) -> AnyView {
        AnyView(ImageComparisonConversionView(viewModel: viewModel))
    }
}

private struct ImageComparisonConversionView: View {
    let viewModel: ConversionViewModel
    @State private var split = 0.5

    private var previewKey: String {
        let source = viewModel.items.first?.sourceURL.path ?? ""
        let format = viewModel.selectedOutputFormat?.fileExtension ?? ""
        return "\(source)|\(format)|\(viewModel.compressionLevel)|\(viewModel.isCompressionCustomized)|\(viewModel.items.count)"
    }

    var body: some View {
        GeometryReader { geo in
            let container = geo.size
            let before = image(at: viewModel.items.first?.sourceURL)
            let rect = displayedRect(imageSize: before?.size ?? container, in: container)

            ZStack {
                ZStack {
                    if let before {
                        Image(nsImage: before)
                            .resizable()
                            .scaledToFit()
                    }

                    if let after = image(at: viewModel.previewURL) {
                        Image(nsImage: after)
                            .resizable()
                            .scaledToFit()
                            .mask(alignment: .trailing) {
                                Rectangle()
                                    .frame(width: rect.width * (1 - split))
                            }
                    }

                    Rectangle()
                        .fill(Color.white)
                        .frame(width: 2, height: rect.height)
                        .position(x: rect.width * split, y: rect.height / 2)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 28, height: 28)
                        .overlay {
                            Image(systemName: "arrow.left.and.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color(white: 0.2))
                        }
                        .shadow(radius: 2)
                        .position(x: rect.width * split, y: rect.height / 2)
                }
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
            }
            .frame(width: container.width, height: container.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let x = value.location.x - rect.minX
                        split = min(max(x / max(rect.width, 1), 0), 1)
                    }
            )
        }
        .padding(16)
        .task(id: previewKey) {
            try? await Task.sleep(for: .milliseconds(180))
            guard !Task.isCancelled else { return }
            await viewModel.updatePreview()
        }
    }

    private func displayedRect(imageSize: CGSize, in container: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0,
              container.width > 0, container.height > 0 else {
            return CGRect(origin: .zero, size: container)
        }
        let scale = min(container.width / imageSize.width, container.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        return CGRect(
            x: (container.width - size.width) / 2,
            y: (container.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
    }

    private func image(at url: URL?) -> NSImage? {
        guard let url else { return nil }
        return NSImage(contentsOf: url)
    }

    private func fitted(_ image: NSImage, width: CGFloat, height: CGFloat) -> some View {
        Image(nsImage: image)
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
    }
}
