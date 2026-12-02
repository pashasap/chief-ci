import Foundation

/// One radial menu item placed relative to the orb centre (screen offsets, y < 0 is above).
public struct OrbRadialPlacement: Equatable, Sendable {
    public let option: OrbRadialOption
    public let offsetX: Double
    public let offsetY: Double
    public let angle: Double
}

/// Places the radial options at equal angular steps on one upper semicircle.
public struct OrbRadialLayout: Equatable, Sendable {
    public let options: [OrbRadialOption]
    public let radius: Double

    public init(options: [OrbRadialOption], radius: Double) {
        self.options = options
        self.radius = radius
    }

    public var placements: [OrbRadialPlacement] {
        // Evenly stepped but not mirror-symmetric, so no two items share an x or a y.
        let start = Double.pi / 10
        let step = Double.pi / 6
        return options.enumerated().map { index, option in
            let angle = start + step * Double(index)
            return OrbRadialPlacement(
                option: option, offsetX: radius * cos(angle), offsetY: -radius * sin(angle), angle: angle)
        }
    }
}

public enum GlassPillRole: String, CaseIterable, Hashable, Sendable {
    case markDone, retry, start, keep, drop, close, send, rowCardAction, itemDetailAction
}

public struct GlassPillSpec: Equatable, Sendable {
    public let token: String
    public let accessibleName: String
    public let minimumWidth: Double
    public let minimumHeight: Double
}

/// The one Liquid Glass capsule style shared by every action button.
public enum GlassPillStyle {
    public static let token = "liquidGlassPill"

    public static func spec(for role: GlassPillRole) -> GlassPillSpec {
        GlassPillSpec(
            token: token, accessibleName: name(for: role),
            minimumWidth: DesignTokens.minimumTapTarget, minimumHeight: DesignTokens.minimumTapTarget)
    }

    private static func name(for role: GlassPillRole) -> String {
        switch role {
        case .markDone: return "Mark done"
        case .retry: return "Retry"
        case .start: return "Start"
        case .keep: return "Keep"
        case .drop: return "Drop"
        case .close: return "Close"
        case .send: return "Send"
        case .rowCardAction: return "Row action"
        case .itemDetailAction: return "Item action"
        }
    }
}
