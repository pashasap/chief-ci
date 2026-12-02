import Foundation
import Observation

/// The single route every typed capture takes: the orb's keyboard composer.
public enum ComposerRoute: Equatable, Sendable {
    case orbWrite

    public static func resolve(for action: RecordingAction) -> ComposerRoute? {
        switch action {
        case .write: return .orbWrite
        case .stop, .discard, .done, .openSettings, .typeInstead: return nil
        }
    }
}

public struct OrbComposerControl: Equatable, Sendable {
    public let label: String
    public let accessibilityLabel: String
}

public struct OrbDiscardConfirmation: Equatable, Sendable {
    public let title: String
    public let confirmLabel: String
    public let cancelLabel: String
}

/// Presentation values of the orb composer; the view draws only from these.
public struct OrbComposerScreen: Equatable, Sendable {
    public static let prompt = "What's on your mind"
    public static let controlLabels = ["Send to Kit ↑", "Close", "Discard draft"]

    public let lineRange = 1...5
    public let placeholder: String
    public let fieldAccessibilityLabel: String
    public let fieldText: String
    public let controls: [OrbComposerControl]
    public let hidesBottomBar: Bool
    public let hidesOrb: Bool
    public let backgroundHiddenFromAccessibility: Bool
    public let backgroundHitTestable: Bool

    init(fieldText: String, presented: Bool) {
        placeholder = Self.prompt
        fieldAccessibilityLabel = Self.prompt
        self.fieldText = fieldText
        controls = Self.controlLabels.map { OrbComposerControl(label: $0, accessibilityLabel: $0) }
        hidesBottomBar = presented
        hidesOrb = presented
        backgroundHiddenFromAccessibility = presented
        backgroundHitTestable = !presented
    }
}

@MainActor
@Observable
public final class OrbComposerModel {
    public private(set) var pendingDiscard: OrbDiscardConfirmation?
    @ObservationIgnored private let typed: TypedCaptureModel

    public init(typed: TypedCaptureModel) {
        self.typed = typed
    }

    public var isPresented: Bool { !typed.isClosed }

    public var screen: OrbComposerScreen {
        OrbComposerScreen(fieldText: typed.text, presented: isPresented)
    }

    /// Closes the composer and keeps the draft.
    public func close() {
        pendingDiscard = nil
        typed.cancel()
    }

    public func requestDiscard() {
        pendingDiscard = OrbDiscardConfirmation(
            title: "Discard this draft?", confirmLabel: "Discard draft", cancelLabel: "Keep draft")
    }

    public func declineDiscard() {
        pendingDiscard = nil
    }

    public func confirmDiscard() {
        guard pendingDiscard != nil else { return }
        pendingDiscard = nil
        typed.discardDraft()
    }
}
