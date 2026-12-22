//
//  ImageCropConversionContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/21.
//

import SwiftUI
import AppKit

struct ImageCropConversionContent: ConversionContentProviding {
    func canPresent(_ viewModel: ConversionViewModel) -> Bool {
        viewModel.isCropping && viewModel.previewItem != nil && viewModel.selectedOutputFormat != nil
    }
    
    func makeView(_ viewModel: ConversionViewModel) -> AnyView {
        AnyView(ImageCropConversionView(viewModel: viewModel))
    }
    
}

private struct ImageCropConversionView: View {
    let viewModel: ConversionViewModel
    @State private var dragStart: CropRect?
    
    var body: some View {
        GeometryReader { geo in
            let source = image(at: viewModel.previewItem?.sourceURL)
            let pixel = pixelSize(of: source)
            HStack(spacing: 0) {
                sourcePane(source: source, pixel: pixel, size: CGSize(width: geo.size.width / 2, height: geo.size.height))
                resultPane(source: source, pixel: pixel, size: CGSize(width: geo.size.width / 2, height: geo.size.height))
            }
            .overlay(alignment: .top) {
                labels
            }
            .overlay(alignment: .bottom) {
                bottomInfo
            }
        }
        .onAppear {
            if let source = image(at: viewModel.previewItem?.sourceURL) {
                viewModel.setCropPixelSize(pixelSize(of: source))
            }
        }
        .task(id: previewTaskID) {
            guard !viewModel.isCropDragging else { return }
            try? await Task.sleep(for: .milliseconds(180))
            guard !Task.isCancelled, !viewModel.isCropDragging else { return }
            await viewModel.updatePreview()
        }
    }
    
    private var previewTaskID: String {
        let rect = viewModel.cropRect
        let format = viewModel.selectedOutputFormat?.fileExtension ?? ""
        return "\(viewModel.previewItem?.sourceURL.path ?? "")|\(format)|\(rect?.x ?? 0)|\(rect?.y ?? 0)|\(rect?.width ?? 0)|\(rect?.height ?? 0)|\(viewModel.isCropDragging)|\(viewModel.compressionLevel)|\(viewModel.selectedIcoSize.rawValue)"
    }
    
    private var labels: some View {
        HStack(alignment: .top) {
            if let beforeBytes = fileSize(at: viewModel.previewItem?.sourceURL) {
                labelText("\(L10n.text("conversion.before")) · \(sizeText(beforeBytes))")
            }
            Spacer()
            if viewModel.isCropDragging || viewModel.isPreviewUpdating {
                labelText("\(L10n.text("conversion.after")) · \(L10n.text("conversion.previewUpdating"))")
            } else if let afterBytes = fileSize(at: viewModel.previewURL) {
                labelText("\(L10n.text("conversion.after")) · \(sizeText(afterBytes))")
            }
            Button {
                viewModel.clearFiles()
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
        }
        
        .padding(10)
    }
    
    private var bottomInfo: some View {
        HStack {
            Button {
                viewModel.finishCrop()
            } label: {
                Text(L10n.text("conversion.doneCropping"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(white: 0.15))
                    .padding(.horizontal, 12)
                    .frame(height: 28)
                    .background(Color(red:0.96, green: 0.84, blue: 0.36))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
            Spacer()
            if let name = viewModel.previewItem?.sourceURL.lastPathComponent {
                Text(name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            Spacer()
        }
        .padding(12)
    }
    
    private func sourcePane(source: NSImage?, pixel: CGSize, size: CGSize) -> some View {
        let rect = displayedRect(imageSize: pixel, in: size)
        return ZStack {
            if let source {
                Image(nsImage: source)
                    .resizable()
                    .scaledToFit()
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
            }
            if let crop = viewModel.cropRect, pixel.width > 0, pixel.height > 0 {
                let box = viewRect(crop, pixel: pixel, imageRect: rect)
                Color.black.opacity(0.35)
                    .mask {
                        Rectangle()
                            .overlay {
                                Rectangle()
                                    .frame(width: box.width, height: box.height)
                                    .position(x: box.midX, y: box.midY)
                                    .blendMode(.destinationOut)
                            }
                            .compositingGroup()
                    }
                Rectangle()
                    .stroke(Color.white, lineWidth: 1)
                    .frame(width: box.width, height: box.height)
                    .position(x: box.midX, y: box.midY)
                    .gesture(moveGesture(crop: crop, pixel: pixel, imageRect: rect))
                handles(box: box, crop: crop, pixel: pixel, imageRect: rect)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }
    
    private func resultPane(source: NSImage?, pixel: CGSize, size: CGSize) -> some View {
        let crop = viewModel.cropRect
        return ZStack {
            if viewModel.selectedOutputFormat?.fileExtension == "pcx" {
                VStack(spacing: 16) {
                    Image(systemName: "doc.questionmark")
                        .font(.system(size: 72))
                        .foregroundStyle(Color(white: 0.75))
                    Text("PCX")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundStyle(Color(white: 0.7))
                }
            } else if viewModel.isCropDragging || viewModel.previewURL == nil {
                if let source, let crop, crop.width > 0, crop.height > 0, pixel.width > 0 {
                    croppedSource(source, crop: crop, pixel: pixel, in: size)
                }
            } else if let preview = image(at: viewModel.previewURL) {
                Image(nsImage: preview)
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }
    
    private func croppedSource(_ source: NSImage, crop: CropRect, pixel: CGSize, in size: CGSize) -> some View {
         let scale = min(size.width / max(crop.width, 1), size.height / max(crop.height, 1))
         let fullWidth = pixel.width * scale
         let fullHeight = pixel.height * scale
         return Image(nsImage: source)
             .resizable()
             .frame(width: fullWidth, height: fullHeight)
             .offset(x: -crop.x * scale, y: -crop.y * scale)
             .frame(width: crop.width * scale, height: crop.height * scale, alignment: .topLeading)
             .clipped()
     }
    
    
    private func handles(box: CGRect, crop: CropRect, pixel: CGSize, imageRect: CGRect) -> some View {
        let points: [(CGFloat, CGFloat)] = [
            (box.minX, box.minY), (box.midX, box.minY), (box.maxX, box.minY),
            (box.minX, box.midY), (box.maxX, box.midY),
            (box.minX, box.maxY), (box.midX, box.maxY), (box.maxX, box.maxY)
        ]
        return ForEach(Array(points.enumerated()), id: \.offset) { index, point in
            Circle()
                .fill(Color.yellow)
                .frame(width: 10, height: 10)
                .position(x: point.0, y: point.1)
                .gesture(resizeGesture(index: index, crop: crop, pixel: pixel, imageRect: imageRect))
        }
    }
    
    
    private func moveGesture(crop: CropRect, pixel: CGSize, imageRect: CGRect) -> some Gesture {
        DragGesture()
            .onChanged { value in
                let start = dragStart ?? crop
                dragStart = start
                let dx = Double(value.translation.width / max(imageRect.width, 1)) * pixel.width
                let dy = Double(value.translation.height / max(imageRect.height, 1)) * pixel.height
                var next = start
                next.x = min(max(start.x + dx, 0), max(pixel.width - start.width, 0))
                next.y = min(max(start.y + dy, 0), max(pixel.height - start.height, 0))
                viewModel.updateCropRect(next)
            }
            .onEnded { _ in
                dragStart = nil
                viewModel.finishCropDrag()
            }
    }
    
    
    private func resizeGesture(index: Int, crop: CropRect, pixel: CGSize, imageRect: CGRect) -> some Gesture {
        DragGesture()
            .onChanged { value in
                let start = dragStart ?? crop
                dragStart = start
                let dx = Double(value.translation.width / max(imageRect.width, 1)) * pixel.width
                let dy = Double(value.translation.height / max(imageRect.height, 1)) * pixel.height
                viewModel.updateCropRect(resized(start, index: index, dx: dx, dy: dy, pixel: pixel))
            }
            .onEnded { _ in
                dragStart = nil
                viewModel.finishCropDrag()
            }
    }
    
    private func resized(_ start: CropRect, index: Int, dx: Double, dy: Double, pixel: CGSize) -> CropRect {
        
        if let ratio = viewModel.cropAspect.ratio {
            return aspectResized(start, index: index, dx: dx, dy: dy, pixel: pixel, ratio: ratio)
        }
        var left = start.x
        var top = start.y
        var right = start.x + start.width
        var bottom = start.y + start.height
        let moveLeft = [0, 3, 5].contains(index)
        let moveRight = [2, 4, 7].contains(index)
        let moveTop = [0, 1, 2].contains(index)
        let moveBottom = [5, 6, 7].contains(index)
        if moveLeft { left = min(max(start.x + dx, 0), right - 1) }
        if moveRight { right = max(min(start.x + start.width + dx, pixel.width), left + 1) }
        if moveTop { top = min(max(start.y + dy, 0), bottom - 1) }
        if moveBottom { bottom = max(min(start.y + start.height + dy, pixel.height), top + 1) }
        return CropRect(x: left, y: top, width: right - left, height: bottom - top)
    }
    
    
    private func aspectResized(_ start: CropRect, index: Int, dx: Double, dy: Double, pixel: CGSize, ratio: Double) -> CropRect {
        var left = start.x
        var top = start.y
        var right = start.x + start.width
        var bottom = start.y + start.height
        let moveLeft = [0, 3, 5].contains(index)
        let moveRight = [2, 4, 7].contains(index)
        let moveTop = [0, 1, 2].contains(index)
        let moveBottom = [5, 6, 7].contains(index)

        if index == 3 || index == 4 {
            if moveLeft { left = start.x + dx }
            if moveRight { right = start.x + start.width + dx }
            let width = max(right - left, 1)
            let height = width / ratio
            let centerY = start.y + start.height / 2
            top = centerY - height / 2
            bottom = centerY + height / 2
        } else if index == 1 || index == 6 {
            if moveTop { top = start.y + dy }
            if moveBottom { bottom = start.y + start.height + dy }
            let height = max(bottom - top, 1)
            let width = height * ratio
            let centerX = start.x + start.width / 2
            left = centerX - width / 2
            right = centerX + width / 2
        } else if abs(dx) >= abs(dy) {
            if moveLeft { left = start.x + dx }
            if moveRight { right = start.x + start.width + dx }
            let width = max(right - left, 1)
            let height = width / ratio
            if moveTop {
                top = bottom - height
            } else {
                bottom = top + height
            }
        } else {
            if moveTop { top = start.y + dy }
            if moveBottom { bottom = start.y + start.height + dy }
            let height = max(bottom - top, 1)
            let width = height * ratio
            if moveLeft {
                left = right - width
            } else {
                right = left + width
            }
        }

        return clampedAspect(
            CropRect(x: left, y: top, width: right - left, height: bottom - top),
            pixel: pixel,
            ratio: ratio
        )
    }

    private func clampedAspect(_ rect: CropRect, pixel: CGSize, ratio: Double) -> CropRect {
        var width = max(rect.width, 1)
        var height = max(rect.height, 1)
        if width > Double(pixel.width) {
            width = Double(pixel.width)
            height = width / ratio
        }
        if height > Double(pixel.height) {
            height = Double(pixel.height)
            width = height * ratio
        }
        var x = rect.x
        var y = rect.y
        x = min(max(x, 0), max(Double(pixel.width) - width, 0))
        y = min(max(y, 0), max(Double(pixel.height) - height, 0))
        return CropRect(x: x, y: y, width: width, height: height)
    }
    
    private func viewRect(_ crop: CropRect, pixel: CGSize, imageRect: CGRect) -> CGRect {
        CGRect(
            x: imageRect.minX + crop.x / pixel.width * imageRect.width,
            y: imageRect.minY + crop.y / pixel.height * imageRect.height,
            width: crop.width / pixel.width * imageRect.width,
            height: crop.height / pixel.height * imageRect.height
        )
    }
    private func displayedRect(imageSize: CGSize, in container: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else { return CGRect(origin: .zero, size: container) }
        let scale = min(container.width / imageSize.width, container.height / imageSize.height)
        let width = imageSize.width * scale
        let height = imageSize.height * scale
        return CGRect(x: (container.width - width) / 2, y: (container.height - height) / 2, width: width, height: height)
    }

    private func pixelSize(of image: NSImage?) -> CGSize {
        guard let image,
              let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return image?.size ?? .zero
        }
        return CGSize(width: cgImage.width, height: cgImage.height)
    }
    
    private func image(at url: URL?) -> NSImage? {
        guard let url else {
            return nil
        }
        return NSImage(contentsOf: url)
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
    
    private func labelText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Color.black.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    

    

    
}
