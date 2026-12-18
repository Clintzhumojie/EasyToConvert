//
//  EmptyConversionContent.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/18.
//

import SwiftUI

struct EmptyConversionContent: ConversionContentProviding {
    func canPresent(_ viewModel: ConversionViewModel) -> Bool {
        viewModel.items.isEmpty
    }
    
    func makeView(_ viewModel: ConversionViewModel) -> AnyView {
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
