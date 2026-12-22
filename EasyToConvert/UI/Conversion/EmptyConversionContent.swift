//
//  EmptyConversionContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI

struct EmptyConversionContent: ContentProviding {
    let viewModel: ConversionViewModel
    func canPresent() -> Bool {
        viewModel.items.isEmpty
    }
    
    func makeView() -> AnyView {
        AnyView(VStack(spacing: 16, content: {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text(L10n.text("conversion.dropHint"))
                .multilineTextAlignment(.center)
                .font(.title)
                .foregroundStyle(.secondary)
        }))
    }
}
