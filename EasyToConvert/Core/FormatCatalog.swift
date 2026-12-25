//
//  FormatCatalog.swift
//  EasyToConvert
//
//  Created by clint on 2026/12/16.
//

import Foundation

struct FormatCatalog {
    let categories: [FormatCategory]

    func item(id: String) -> FormatItem? {
        categories.flatMap(\.formats).first { $0.id == id }
    }
}

struct FormatCategory: Identifiable {
    let id: String
    let titleKey: String
    let formats: [FormatItem]
}

struct FormatItem: Identifiable, Hashable {
    let id: String
    let title: String
}

struct LoadedFormatConfiguration {
    let catalog: FormatCatalog
    let routes: ConversionRouteTable
}

struct FormatDefinition: Decodable {
    let id: String
    let title: String
    let canInput: Bool
    let canOutput: Bool
}

struct FormatCategoryFile: Decodable {
    let id: String
    let titleKey: String
    let formats: [String]
}

struct ConversionStepTemplateFile: Decodable {
    let tool: String
    let output: String
}

struct ConversionRouteRuleFile: Decodable {
    let sources: [String]
    let targets: [String]
    let steps: [ConversionStepTemplateFile]
}

struct FormatCatalogFile: Decodable {
    let formats: [FormatDefinition]
    let categories: [FormatCategoryFile]
    let routes: [ConversionRouteRuleFile]
}

enum FormatConfigurationError: Error, CustomStringConvertible {
    case duplicateFormat(String)
    case unknownCategoryFormat(String)
    case categoryFormatNotOutput(String)
    case unknownRouteFormat(String)
    case routeSourceNotInput(String)
    case routeTargetNotOutput(String)
    case unknownIntermediateFormat(String)
    case unknownTool(String)
    case emptySteps
    case inputWithoutRoute(String)
    case outputWithoutRoute(String)
    case overlappingRoute(source: String, target: String)

    var description: String {
        switch self {
        case .duplicateFormat(let id):
            return "重复的格式 id：\(id)"
        case .unknownCategoryFormat(let id):
            return "菜单引用了未定义的格式：\(id)"
        case .categoryFormatNotOutput(let id):
            return "菜单引用了不能作为输出的格式：\(id)"
        case .unknownRouteFormat(let id):
            return "转换路径引用了未定义的格式：\(id)"
        case .routeSourceNotInput(let id):
            return "转换路径的 source 不能作为输入：\(id)"
        case .routeTargetNotOutput(let id):
            return "转换路径的 target 不能作为输出：\(id)"
        case .unknownIntermediateFormat(let id):
            return "转换步骤引用了未定义的中间格式：\(id)"
        case .unknownTool(let id):
            return "转换步骤引用了未知工具：\(id)"
        case .emptySteps:
            return "转换路径没有步骤"
        case .inputWithoutRoute(let id):
            return "可作为输入的格式没有配置 source 路径：\(id)"
        case .outputWithoutRoute(let id):
            return "可作为输出的格式没有配置 target 路径：\(id)"
        case .overlappingRoute(let source, let target):
            return "同一对格式匹配到多条路径：\(source) -> \(target)"
        }
    }
}

enum FormatConfigurationBuilder {
    static func build(_ file: FormatCatalogFile) throws -> LoadedFormatConfiguration {
        
        let definitions =  try file.formats.reduce(into: [String: FormatDefinition]()){ dict, format in
            let id = format.id.lowercased()
            if dict[id] != nil {
                throw FormatConfigurationError.duplicateFormat(id)
            }
            dict[id] = FormatDefinition(
                id: id,
                title: format.title,
                canInput: format.canInput,
                canOutput: format.canOutput
            )
        }
        
       let categories = try file.categories.map { category in
            let items:[FormatItem] =  try category.formats.map { format in
                let id = format.lowercased()
                guard let definition = definitions[id] else {
                    throw FormatConfigurationError.unknownCategoryFormat(id)
                }
                guard definition.canOutput else {
                    throw FormatConfigurationError.categoryFormatNotOutput(id)
                }
                return FormatItem(id: definition.id, title: definition.title)
            }
            
           return FormatCategory(id: category.id, titleKey: category.titleKey, formats: items)
        }

        var rules: [ConversionRouteRule] = []
        var pairCount: [String: Int] = [:]

        for route in file.routes {
            guard !route.steps.isEmpty else {
                throw FormatConfigurationError.emptySteps
            }

            let sources = try route.sources.reduce(into: Set<String>()) { set, rawID in
                let id = rawID.lowercased()
                guard let definition = definitions[id] else {
                    throw FormatConfigurationError.unknownRouteFormat(id)
                }
                guard definition.canInput else {
                    throw FormatConfigurationError.routeSourceNotInput(id)
                }
                set.insert(FormatExtension.normalized(id))
            }
            
           let targets = try route.targets.reduce(into: Set<String>()) { set, rawID in
                
               let id = rawID.lowercased()
               guard let definition = definitions[id] else {
                   throw FormatConfigurationError.unknownRouteFormat(id)
               }
               guard definition.canOutput else {
                   throw FormatConfigurationError.routeTargetNotOutput(id)
               }
               set.insert(FormatExtension.normalized(id))
            }
                        
            let steps = try route.steps.map { stepTempItem in
                guard let tool = ConversionToolID(rawValue: stepTempItem.tool) else {
                    throw FormatConfigurationError.unknownTool(stepTempItem.tool)
                }
                let output: ConversionStepOutput
                if stepTempItem.output == "target" {
                    output = .target
                } else {
                    let id = stepTempItem.output.lowercased()
                    guard definitions[id] != nil else {
                        throw FormatConfigurationError.unknownIntermediateFormat(id)
                    }
                    output = .format(FormatExtension.normalized(id))
                }
                return ConversionStepTemplate(tool: tool, output: output)
            }
            
            

            for source in sources {
                for target in targets {
                    let key = source + "->" + target
                    pairCount[key, default: 0] += 1
                    if pairCount[key, default: 0] > 1 {
                        throw FormatConfigurationError.overlappingRoute(source: source, target: target)
                    }
                }
            }

            rules.append(ConversionRouteRule(sources: sources, targets: targets, steps: steps))
        }

        let routeSources = Set(rules.flatMap(\.sources))
        let routeTargets = Set(rules.flatMap(\.targets))
        for definition in definitions.values {
            let canonical = FormatExtension.normalized(definition.id)
            if definition.canInput && !routeSources.contains(canonical) {
                throw FormatConfigurationError.inputWithoutRoute(definition.id)
            }
            if definition.canOutput && !routeTargets.contains(canonical) {
                throw FormatConfigurationError.outputWithoutRoute(definition.id)
            }
        }

        return LoadedFormatConfiguration(
            catalog: FormatCatalog(categories: categories),
            routes: ConversionRouteTable(rules: rules)
        )
    }
}
