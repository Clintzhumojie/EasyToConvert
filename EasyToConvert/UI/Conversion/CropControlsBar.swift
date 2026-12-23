//
//  CropControlsBar.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/21.
//

import SwiftUI

struct CropControlsBar: View {
    let viewModel: ConversionViewModel
    @State private var widthText = ""
    @State private var heightText = ""
    @State private var xText = ""
    @State private var yText = ""

    var body: some View {
        HStack(spacing: 10) {
            Spacer()
            Menu {
                ForEach(CropAspect.allCases) { aspect in
                    Button(aspect.title) {
                        viewModel.selectCropAspect(aspect)
                    }
                    .disabled(isGIF && aspect != .free)
                }
            } label: {
                HStack(spacing: 6) {
                    Text(viewModel.cropAspect.title)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                }
                .font(.system(size: 13))
                .foregroundStyle(Color(white: 0.2))
                .padding(.horizontal, 10)
                .frame(height: 28)
                .background(Color(white: 0.94))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .menuStyle(.borderlessButton)
            .fixedSize()

            Button {
                viewModel.resetCrop()
            } label: {
                Text(L10n.text("conversion.reset"))
                    .font(.system(size: 13))
                    .foregroundStyle(Color(white: 0.2))
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(Color(white: 0.94))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)

            field("W", text: $widthText, field: .width)
            field("H", text: $heightText, field: .height)
            field("X", text: $xText, field: .x)
            field("Y", text: $yText, field: .y)
            Spacer()
        }
        .onAppear { syncFields() }
        .onChange(of: viewModel.cropRect) { _, _ in
            syncFields()
        }
    }

    private var isGIF: Bool {
        viewModel.selectedOutputFormat?.fileExtension == "gif"
    }

    private func field(_ title: String, text: Binding<String>, field: CropField) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(white: 0.25))
            TextField(String(""), text: text)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .frame(width: 52, height: 26)
                .background(Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(Color(white: 0.82), lineWidth: 1)
                }
                .onSubmit {
                    commit(field, text: text.wrappedValue)
                }
        }
    }

    private func commit(_ field: CropField, text: String) {
        guard let value = Double(text) else {
            syncFields()
            return
        }
        viewModel.setCropNumber(field, value)
        syncFields()
    }

    private func syncFields() {
        guard let rect = viewModel.cropRect else { return }
        widthText = String(Int(rect.width.rounded()))
        heightText = String(Int(rect.height.rounded()))
        xText = String(Int(rect.x.rounded()))
        yText = String(Int(rect.y.rounded()))
    }
}



