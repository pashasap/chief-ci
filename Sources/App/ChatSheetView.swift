import SwiftUI
import Core

/// Thin sheet over the Core chat model: it renders the Core screen values and forwards text.
/// The root mounts it as a full-height layer, so it fills the space from below the status bar to the keyboard top.
@MainActor
struct ChatSheetView: View {
    private let screen = ChatSheetScreen()
    let environment: AppEnvironment
    let onClose: () -> Void

    @State private var chat: ChatSessionModel
    @FocusState private var composerFocused: Bool

    init(environment: AppEnvironment, onClose: @escaping () -> Void) {
        self.environment = environment
        self.onClose = onClose
        _chat = State(initialValue: environment.makeChatSession())
    }

    var body: some View {
        VStack(spacing: screen.metrics.sheetSpacing) {
            header
            turns
            notice
            composer
        }
        .padding(.vertical, screen.metrics.verticalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            sheetShape
                .fill(Theme.color(DesignTokens.surfaceDeep))
                .ignoresSafeArea(.container, edges: .bottom)
        }
        .padding(.top, screen.metrics.sheetTopMargin)
        .task { await openSession() }
        .task { await focusComposer() }
        .onAppear { composerFocused = true }
        .onDisappear { chat.close() }
    }

    private var sheetShape: UnevenRoundedRectangle {
        let radius = screen.metrics.sheetCornerRadius
        return UnevenRoundedRectangle(topLeadingRadius: radius, topTrailingRadius: radius, style: .continuous)
    }

    private var header: some View {
        HStack {
            Text(screen.labels.title)
                .font(.headline)
                .foregroundStyle(Theme.color(DesignTokens.text))
            Spacer()
            Button(action: closeChat) { pillLabel(screen.labels.close, tint: Theme.primaryWhite.opacity(0.84)) }
                .buttonStyle(.plain)
                .accessibilityLabel(screen.labels.closeAccessibility)
        }
        .padding(.horizontal, screen.metrics.horizontalPadding)
    }

    private var turns: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: screen.metrics.turnSpacing) {
                    ForEach(Array(chat.turns.enumerated()), id: \.offset) { index, turn in
                        bubble(turn, index: index)
                    }
                }
                .padding(.horizontal, screen.metrics.horizontalPadding)
            }
            .defaultScrollAnchor(.bottom)
            .frame(maxHeight: .infinity)
            .onChange(of: chat.turns.count) { _, _ in
                if let last = chat.turns.indices.last {
                    proxy.scrollTo(last, anchor: .bottom)
                }
            }
        }
    }

    @ViewBuilder
    private var notice: some View {
        if let notice = chat.notice {
            Text(notice)
                .font(.footnote)
                .foregroundStyle(Theme.color(DesignTokens.warning))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, screen.metrics.horizontalPadding)
                .accessibilityLabel(notice)
        }
    }

    private func bubble(_ turn: ChatTurn, index: Int) -> some View {
        Text(turn.content)
            .font(.body)
            .foregroundStyle(Theme.color(DesignTokens.text))
            .padding(screen.metrics.bubblePadding)
            .frame(maxWidth: .infinity, alignment: turn.role == .user ? .trailing : .leading)
            .background(Theme.color(DesignTokens.card), in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
            .accessibilityLabel(screen.spokenText(for: turn))
            .id(index)
    }

    private var composer: some View {
        HStack(spacing: screen.metrics.composerSpacing) {
            TextField(screen.labels.fieldPrompt, text: Binding(
                get: { chat.draft },
                set: { chat.draft = $0 }))
                .textFieldStyle(.plain)
                .frame(minHeight: screen.metrics.fieldMinimumHeight)
                .contentShape(Rectangle())
                .focused($composerFocused)
                .accessibilityLabel(screen.labels.fieldAccessibility)
            Button {
                Task { await chat.send(text: chat.draft) }
            } label: {
                pillLabel(screen.sendTitle(isSending: chat.isSending), tint: Theme.accent)
            }
            .buttonStyle(.plain)
            .disabled(chat.isSending)
            .accessibilityLabel(screen.labels.sendAccessibility)
        }
        .frame(minHeight: Theme.minimumTapTarget)
        .padding(.horizontal, screen.metrics.horizontalPadding)
    }

    /// The shared glass capsule: one line, at least the minimum tap height.
    private func pillLabel(_ title: String, tint: Color) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(tint)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .frame(minHeight: screen.metrics.pillMinimumHeight)
            .glassPill(tint, horizontalPadding: screen.metrics.pillHorizontalPadding)
            .contentShape(Capsule())
    }

    /// Focus on open. The first request runs after one layout pass; the second covers the orb path,
    /// where the radial menu is still closing and can drop the first request.
    private func focusComposer() async {
        await _Concurrency.Task.yield()
        composerFocused = true
        let wait = Duration.milliseconds(screen.metrics.focusRetryMilliseconds)
        do { try await _Concurrency.Task.sleep(for: wait) } catch { return }
        if !composerFocused { composerFocused = true }
    }

    /// Opens the in-memory chat; the audit stop also asks its one fixed question first.
    private func openSession() async {
        chat.open()
        guard let audit = environment.audit, audit.stop.id == "chat-exchange" else { return }
        await chat.send(text: ChatSheetScreen.seedQuestion)
    }

    private func closeChat() {
        chat.close()
        onClose()
    }
}
