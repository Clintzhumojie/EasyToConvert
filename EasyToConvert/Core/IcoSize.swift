import Foundation

enum IcoSize: String, CaseIterable, Identifiable {
    case standard
    case size16
    case size24
    case size32
    case size48
    case size64
    case size128
    case size256
    case multi

    var id: String { rawValue }

    var pixelSize: Int {
        switch self {
        case .standard, .size48:
            return 48
        case .size16:
            return 16
        case .size24:
            return 24
        case .size32:
            return 32
        case .size64:
            return 64
        case .size128:
            return 128
        case .size256, .multi:
            return 256
        }
    }

    var title: String {
        switch self {
        case .standard:
            return L10n.text("conversion.default")
        case .size16:
            return "16x16"
        case .size24:
            return "24x24"
        case .size32:
            return "32x32"
        case .size48:
            return "48x48"
        case .size64:
            return "64x64"
        case .size128:
            return "128x128"
        case .size256:
            return "256x256"
        case .multi:
            return "multi"
        }
    }
}
