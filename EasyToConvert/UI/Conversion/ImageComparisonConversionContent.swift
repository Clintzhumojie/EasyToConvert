//
//  ImageComparisonConversionContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI
import AppKit

struct ImageComparisonConversionContent: ContentProviding {
    let viewModel: ConversionViewModel

    func canPresent() -> Bool {
        guard viewModel.selectedOutputFormat != nil else {
            return false
        }
        if viewModel.items.count == 1 {
            return !viewModel.isComparePreviewDismissed
        }
        
        return viewModel.isShowingListPreview && viewModel.items.count > 1
    }
    
    func makeView() -> AnyView {
        AnyView(ImageComparisonConversionView(viewModel: viewModel))
    }
}

private struct ImageComparisonConversionView: View {
    let viewModel: ConversionViewModel
    @State private var split = 0.5
    @State private var beforeImage: NSImage?
    @State private var afterImage: NSImage?

    private var previewKey: String {
        let source = viewModel.previewItem?.sourceURL.path ?? ""
        let format = viewModel.selectedOutputFormat?.fileExtension ?? ""
        return "\(source)|\(format)|\(viewModel.compressionLevel)|\(viewModel.isCompressionCustomized)|\(viewModel.items.count)|\(viewModel.selectedIcoSize.rawValue)"
    }

    private var displayImageKey: String {
        let source = viewModel.previewItem?.sourceURL.path ?? ""
        let preview = viewModel.previewURL?.path ?? ""
        return "\(source)|\(preview)"
    }

    var body: some View {
        GeometryReader { geo in
            let container = geo.size
            let before = beforeImage
            let rect = displayedRect(imageSize: before?.size ?? container, in: container)

            ZStack {
                if viewModel.selectedOutputFormat?.fileExtension == "pcx" {
                    HStack(spacing: 0) {
                        ZStack {
                            if let before {
                                Image(nsImage: before)
                                    .resizable()
                                    .scaledToFit()
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        VStack(spacing: 16) {
                            Image(systemName: "doc.questionmark")
                                .font(.system(size: 72))
                                .foregroundStyle(Color(white: 0.75))
                            Text(verbatim: "PCX")
                                .font(.system(size: 28, weight: .medium))
                                .foregroundStyle(Color(white: 0.7))
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                } else {
                    ZStack {
                        if let before {
                            Image(nsImage: before)
                                .resizable()
                                .scaledToFit()
                        }

                        if let after = afterImage {
                            previewImage(after)
                                .frame(width: rect.width, height: rect.height)
                                .mask(alignment: .trailing) {
                                    Rectangle()
                                        .frame(width: rect.width * (1 - split))
                                }
                        }

                        Rectangle()
                            .fill(Color(white: 0.72))
                            .frame(width: 4, height: rect.height)
                            .position(x: rect.width * split, y: rect.height / 2)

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

                comparisonLabels
                cropButton
                previewFileName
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
        .task(id: previewKey) {
            try? await Task.sleep(for: .milliseconds(180))
            guard !Task.isCancelled else { return }
            await viewModel.updatePreview()
        }
        .task(id: displayImageKey) {
            beforeImage = image(at: viewModel.previewItem?.sourceURL)
            afterImage = image(at: viewModel.previewURL)
        }
    }
    
    private var cropButton: some View {
        Button {
            viewModel.beginCrop()
        } label: {
            Image(systemName: "crop")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(white: 0.25))
                .frame(width: 32, height: 28)
                .background(Color(white: 0.94))
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L10n.text("conversion.crop"))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .padding(12)
        .highPriorityGesture(
            TapGesture().onEnded {
                viewModel.beginCrop()
            }
        )
    }
    
    private var previewFileName: some View {
        Group {
            if let name = viewModel.previewItem?.sourceURL.lastPathComponent {
                Text(name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .padding(12)
        .allowsHitTesting(false)
    }

    private func displayedRect(imageSize: CGSize, in container: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0,
              container.width > 0, container.height > 0 else {
            return CGRect(origin: .zero, size: container)
        }

        var width = container.width
        var height = width * imageSize.height / imageSize.width
        if height > container.height {
            height = container.height
            width = height * imageSize.width / imageSize.height
        }

        return CGRect(
            x: (container.width - width) / 2,
            y: (container.height - height) / 2,
            width: width,
            height: height
        )
    }
    
    private var comparisonLabels: some View {
        HStack(alignment: .top) {
            if let beforeBytes = fileSize(at: viewModel.previewItem?.sourceURL) {
                labelText("\(L10n.text("conversion.before")) · \(sizeText(beforeBytes))")
            }
            Spacer()
            if viewModel.isPreviewUpdating {
                labelText(L10n.text("conversion.previewUpdating"))
            } else if let beforeBytes = fileSize(at: viewModel.previewItem?.sourceURL),
                      let afterBytes = fileSize(at: viewModel.previewURL) {
                labelText("\(L10n.text("conversion.after")) · \(sizeText(afterBytes)) · \(changeText(before: beforeBytes, after: afterBytes))")
            }
            Button {
                viewModel.closeComparePreview()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Color.black.opacity(0.72))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.text("conversion.close"))
            .highPriorityGesture(
                TapGesture().onEnded {
                    viewModel.closeComparePreview()
                }
            )
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func labelText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func fileSize(at url: URL?) -> Int64? {
        guard let url,
              let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize else {
            return nil
        }
        return Int64(size)
    }

    private func sizeText(_ bytes: Int64) -> String {
        if bytes < 1_000_000 {
            return String(format: "%.1f KB", locale: Locale(identifier: "en_US_POSIX"), Double(bytes) / 1000)
        }
        return String(format: "%.1f MB", locale: Locale(identifier: "en_US_POSIX"), Double(bytes) / 1_000_000)
    }

    private func changeText(before: Int64, after: Int64) -> String {
        guard before > 0 else { return "" }
        if before == after {
            return L10n.text("conversion.sameSize")
        }
        let percent = abs(Double(after - before) / Double(before) * 100)
        let direction = after > before
            ? L10n.text("conversion.larger")
            : L10n.text("conversion.smaller")
        if percent < 0.1 {
            return "<0.1% \(direction)"
        }
        return String(format: "%.1f%% %@", locale: Locale(identifier: "en_US_POSIX"), percent, direction)
    }
    
    @ViewBuilder
    private func previewImage(_ image: NSImage) -> some View {
        if viewModel.previewURL?.pathExtension.lowercased() == "ico",
           let cropped = croppedTransparentEdges(image) {
            Image(nsImage: cropped)
                .resizable()
        } else {
            Image(nsImage: image)
                .resizable()
                .scaledToFit()
        }
    }

    private func croppedTransparentEdges(_ image: NSImage) -> NSImage? {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }
        let width = cgImage.width
        let height = cgImage.height
        guard width > 0, height > 0 else { return nil }

        let bytesPerRow = width * 4
        var pixels = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var minX = width
        var minY = height
        var maxX = -1
        var maxY = -1
        for y in 0..<height {
            for x in 0..<width {
                let alpha = pixels[y * bytesPerRow + x * 4 + 3]
                if alpha > 0 {
                    minX = min(minX, x)
                    maxX = max(maxX, x)
                    minY = min(minY, y)
                    maxY = max(maxY, y)
                }
            }
        }
        guard maxX >= minX, maxY >= minY else { return image }

        let crop = CGRect(
            x: minX,
            y: height - 1 - maxY,
            width: maxX - minX + 1,
            height: maxY - minY + 1
        )
        guard let cropped = cgImage.cropping(to: crop) else { return image }
        return NSImage(
            cgImage: cropped,
            size: NSSize(width: cropped.width, height: cropped.height)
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
