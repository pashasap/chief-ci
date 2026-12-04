import SwiftUI
import Core

struct DynamicComposerSheet: View {
    let model: TypedCaptureModel
    let availability: RecordAvailability
    let onDismiss: () -> Void

    @State private var orbComposer: OrbComposerModel
    @FocusState private var fieldFocused: Bool

    init(model: TypedCaptureModel, availability: RecordAvailability, onDismiss: @escaping () -> Void) {
        self.model = model
        self.availability = availability
        self.onDismiss = onDismiss
        _orbComposer = State(initialValue: OrbComposerModel(typed: model))
    }

    private var textBinding: Binding<String> {
        Binding(get: { model.text }, set: { model.text = $0 })
    }

    var body: some View {
        let screen = TypedCaptureScreen(model: model, text: model.text, recordAvailability: availability)
        VStack(alignment: .leading, spacing: 12) {
            headerRow(screen)
            if let chip = screen.attachmentChipText {
                attachmentChip(chip)
            }
            composerField(screen)
            if let message = screen.message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Theme.roseReject)
                    .wrapping()
            }
            footerRow(screen)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlassTile(glow: .cyan)
        .padding(.horizontal, 12)
        .task {
            await _Concurrency.Task.yield()
            fieldFocused = true
        }
        .onChange(of: model.isClosed) { _, closed in
            if closed { onDismiss() }
        }
    }

    private func headerRow(_ screen: TypedCaptureScreen) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.glowCyan)
                .accessibilityHidden(true)
            Text(screen.heading)
                .font(.headline)
                .foregroundStyle(Theme.text)
                .wrapping()
            Spacer()
        }
    }

    private func attachmentChip(_ label: String) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(Theme.heroEnd)
                .lineLimit(1)
                .truncationMode(.middle)
            Button {
                model.clearAttachment()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
                    .frame(minWidth: 28, minHeight: 28)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove attachment")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Theme.selectedTabFill.opacity(0.9), in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.glowCyan.opacity(0.35), lineWidth: 1))
    }

    private func composerField(_ screen: TypedCaptureScreen) -> some View {
        TextField(orbComposer.screen.placeholder, text: textBinding, axis: .vertical)
            .lineLimit(1...5)
            .textFieldStyle(.plain)
            .font(.body)
            .foregroundStyle(Theme.text)
            .focused($fieldFocused)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Theme.surfaceDeep.opacity(0.65), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Theme.primaryWhite.opacity(0.14), lineWidth: 1)
            )
            .accessibilityLabel(orbComposer.screen.fieldAccessibilityLabel)
    }

    private func footerRow(_ screen: TypedCaptureScreen) -> some View {
        let controls = orbComposer.screen.controls
        // Each label stays on one line; the row wraps to a second row when the pills do not fit.
        return PillFlowLayout(spacing: 10) {
            ForEach(Array(controls.enumerated()), id: \.offset) { index, control in
                footerButton(control, isPrimary: index == 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .confirmationDialog(
            orbComposer.pendingDiscard?.title ?? "", isPresented: discardPresented, titleVisibility: .visible
        ) {
            if let pending = orbComposer.pendingDiscard {
                Button(pending.confirmLabel, role: .destructive) {
                    orbComposer.confirmDiscard()
                    onDismiss()
                }
                Button(pending.cancelLabel, role: .cancel) { orbComposer.declineDiscard() }
            }
        }
    }

    private var discardPresented: Binding<Bool> {
        Binding(get: { orbComposer.pendingDiscard != nil }, set: { if !$0 { orbComposer.declineDiscard() } })
    }

    @ViewBuilder
    private func footerButton(_ control: OrbComposerControl, isPrimary: Bool) -> some View {
        let enabled = true
        Button {
            perform(control.label)
        } label: {
            Text(control.label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isPrimary ? Theme.primaryWhite : Theme.text)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 12)
                .frame(minWidth: Theme.minimumTapTarget, minHeight: Theme.minimumTapTarget)
                .background(footerBackground(isPrimary: isPrimary, enabled: enabled))
                .clipShape(Capsule())
                .overlay {
                    Capsule().strokeBorder(Theme.primaryWhite.opacity(isPrimary ? 0.25 : 0.16), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(control.accessibilityLabel)
    }

    private func footerBackground(isPrimary: Bool, enabled: Bool) -> some ShapeStyle {
        if isPrimary {
            return AnyShapeStyle(LinearGradient(
                colors: [Theme.glowCyan, Theme.glowBlue],
                startPoint: .leading, endPoint: .trailing))
        }
        return AnyShapeStyle(Theme.glassBaseMid.opacity(enabled ? 0.72 : 0.4))
    }

    private func perform(_ label: String) {
        switch label {
        case OrbComposerScreen.controlLabels[0]:
            _Concurrency.Task { await model.submit() }
        case OrbComposerScreen.controlLabels[1]:
            orbComposer.close()
            onDismiss()
        default:
            orbComposer.requestDiscard()
        }
    }
}
