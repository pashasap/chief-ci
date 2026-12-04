import Foundation

/// Pure arithmetic from the system-reported keyboard frame (prediction bar included) to a bottom inset.
public enum KeyboardInset {
    /// Distance from the container bottom up to the keyboard top; zero when the keyboard is hidden or does not overlap.
    public static func bottom(containerBottom: Double, keyboardTop: Double, keyboardHeight: Double) -> Double {
        guard keyboardHeight > .zero, keyboardTop < containerBottom else { return .zero }
        var inset = max(.zero, containerBottom - keyboardTop)
        // Floating-point subtraction can leave the composer a hair below the keyboard top; round the inset up.
        while inset > .zero, containerBottom - inset > keyboardTop { inset = inset.nextUp }
        return inset
    }

    /// Space below the typed composer card while it sits on the keyboard edge, in points.
    /// The glass keyboard panel draws its rounded top about 16 points above its layout edge;
    /// this leaves about 10 points of visible space between the card and the panel.
    public static let composerClearance: Double = 26
}

/// One composer control frame in screen coordinates.
public struct OrbComposerControlFrame: Equatable, Sendable {
    public let minY: Double
    public let maxY: Double
    public var height: Double { maxY - minY }
}

/// Where the composer and its three controls sit for a given keyboard frame.
public struct OrbComposerLayout: Equatable, Sendable {
    public let bottomInset: Double
    public let composerBottom: Double
    public let controlFrames: [OrbComposerControlFrame]

    public init(containerBottom: Double, keyboardTop: Double, keyboardHeight: Double) {
        let inset = KeyboardInset.bottom(
            containerBottom: containerBottom, keyboardTop: keyboardTop, keyboardHeight: keyboardHeight)
        let bottom = containerBottom - inset
        let top = bottom - DesignTokens.minimumTapTarget
        bottomInset = inset
        composerBottom = bottom
        controlFrames = OrbComposerScreen.controlLabels.map { _ in
            OrbComposerControlFrame(minY: top, maxY: bottom)
        }
    }
}
