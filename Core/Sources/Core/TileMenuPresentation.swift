import Foundation

public enum TileMenuEntryKind: String, CaseIterable, Equatable, Sendable {
    case taskDetails, moveToToday, moveToIdeas, change, goodFraming, badFraming
}

public struct TileMenuEntry: Equatable, Sendable {
    public var kind: TileMenuEntryKind
    public var title: String
}

/// The one three-dot menu of a task tile, as plain values.
public struct TileMenuPresentation: Equatable, Sendable {
    public var accessibilityLabel: String
    public var minimumWidth: Double
    public var minimumHeight: Double
    public var entries: [TileMenuEntry]
}

public extension UniversalTaskTile {
    /// The accessible name of the one menu button.
    static let menuAccessibleName = "More actions"

    static let menuEntryTitles: [(kind: TileMenuEntryKind, title: String)] = [
        (.taskDetails, "Task details"), (.moveToToday, "Move to Today"), (.moveToIdeas, "Move to Ideas"),
        (.change, "Change"), (.goodFraming, "Good framing"), (.badFraming, "Bad framing"),
    ]

    var menu: TileMenuPresentation {
        TileMenuPresentation(
            accessibilityLabel: Self.menuAccessibleName,
            minimumWidth: DesignTokens.minimumTapTarget,
            minimumHeight: DesignTokens.minimumTapTarget,
            entries: Self.menuEntryTitles.map { TileMenuEntry(kind: $0.kind, title: $0.title) })
    }
}

public extension TodayScreen {
    /// Runs one entry of the tile menu: details open the metadata sheet, moves send their command.
    func performMenuEntry(_ kind: TileMenuEntryKind, on tile: UniversalTaskTile) async {
        switch kind {
        case .taskDetails:
            if model.inbox.snapshot?.tasks.contains(where: { $0.handle == tile.id }) == true {
                model.moreHandle = tile.id
            }
        case .moveToToday: await performTileMove(.today, on: tile)
        case .moveToIdeas: await performTileMove(.ideas, on: tile)
        case .change, .goodFraming, .badFraming: break
        }
    }
}
