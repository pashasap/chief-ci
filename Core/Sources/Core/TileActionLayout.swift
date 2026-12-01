import Foundation

/// One tile action as the view draws it: a whole word on one line, never hyphenated.
public struct TileActionControl: Equatable, Sendable {
    public let kind: TileActionKind
    public var label: String { kind.label }
    public let minimumWidth: Double
    public let minimumHeight: Double
    /// Always one line: a label is never broken or wrapped.
    public let lineLimit: Int?
    public let hyphenates: Bool
}

/// Where the four tile actions sit. At the default text size they share one row;
/// at the largest text sizes they stack in pairs, still one whole word per line.
public struct TileActionLayout: Equatable, Sendable {
    public let rows: [[TileActionControl]]
    /// A label shrinks before it is ever broken mid-word.
    public let labelMinimumScaleFactor: Double = 0.75

    public init(width: Double, largestText: Bool, actions: [TileActionKind] = TileActionKind.allCases) {
        let controls = actions.map {
            TileActionControl(
                kind: $0, minimumWidth: DesignTokens.minimumTapTarget,
                minimumHeight: DesignTokens.minimumTapTarget, lineLimit: 1, hyphenates: false)
        }
        if largestText || width < 280 {
            rows = stride(from: 0, to: controls.count, by: 2).map {
                Array(controls[$0..<min($0 + 2, controls.count)])
            }
        } else {
            rows = controls.isEmpty ? [] : [controls]
        }
    }
}
