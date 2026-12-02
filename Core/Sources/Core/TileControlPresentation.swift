import Foundation

/// One tappable control of a tile, as plain values: what it shows and what it says to VoiceOver.
public struct TileControlPresentation: Equatable, Sendable {
    public var label: String
    public var accessibilityLabel: String
    public var minimumWidth: Double = DesignTokens.minimumTapTarget
    public var minimumHeight: Double = DesignTokens.minimumTapTarget

    public init(label: String, accessibilityLabel: String) {
        self.label = label
        self.accessibilityLabel = accessibilityLabel
    }
}

public extension UniversalTaskTile {
    /// The Move menu's controls: one per move option, each with a spoken label.
    var moveControls: [TileControlPresentation] {
        moveOptions.map { TileControlPresentation(label: $0.label, accessibilityLabel: $0.accessibilityLabel) }
    }

    /// Every control the tile shows: its actions, More, Move and each move option.
    var controlPresentations: [TileControlPresentation] {
        var controls = visibleActions.map { TileControlPresentation(label: $0.label, accessibilityLabel: $0.label) }
        let menuName = menu.accessibilityLabel
        controls.append(TileControlPresentation(label: menuName, accessibilityLabel: menuName))
        return controls
    }
}
