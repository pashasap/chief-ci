import SwiftUI
import UIKit
import Core

/// Forwards the system keyboard frame (prediction bar included) to the Core inset function.
@MainActor @Observable
final class KeyboardFrameAdapter {
    private(set) var frame: CGRect = .zero
    @ObservationIgnored nonisolated(unsafe) private var token: NSObjectProtocol?

    init() {
        token = NotificationCenter.default.addObserver(
            forName: UIResponder.keyboardWillChangeFrameNotification, object: nil, queue: .main
        ) { [weak self] note in
            let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect ?? .zero
            MainActor.assumeIsolated { self?.frame = end }
        }
    }

    deinit { if let token { NotificationCenter.default.removeObserver(token) } }

    func inset(containerBottom: CGFloat) -> CGFloat {
        CGFloat(KeyboardInset.bottom(
            containerBottom: Double(containerBottom),
            keyboardTop: Double(frame.minY), keyboardHeight: Double(frame.height)))
    }
}
