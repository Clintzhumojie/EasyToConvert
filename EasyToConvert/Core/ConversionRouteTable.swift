//
//  ConversionRouteTable.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/24.
//

import Foundation

struct ConversionRouteTable {
    private let rules: [ConversionRouteRule]

    init(rules: [ConversionRouteRule]) {
        self.rules = rules
    }

    func steps(sourceExtension: String, targetExtension: String) -> [ConversionStep]? {
        let source = FormatExtension.normalized(sourceExtension)
        let target = FormatExtension.normalized(targetExtension)

        let matched = rules.filter { rule in
            rule.sources.contains(source) && rule.targets.contains(target)
        }

        guard matched.count == 1, let rule = matched.first, !rule.steps.isEmpty else {
            return nil
        }

        return rule.steps.map { step in
            let outPutExtension: String
            switch step.output {
            case .target:
                outPutExtension = target
            case .format(let value):
                outPutExtension = value
            }
            return ConversionStep(tool: step.tool, outputExtension: outPutExtension)
        }
    }
}
