import SwiftUI
import Foundation

struct StopwatchCardView: View {
    let stopwatch: Stopwatch
    let index: Int
    let now: TimeInterval
    @ObservedObject var settings: AppSettings

    let onToggle: () -> Void
    let onLap: () -> Void
    let onReset: () -> Void
    let onShowLaps: () -> Void
    let onMoveUp: () -> Void
    let onMoveDown: () -> Void
    let onColor: () -> Void
    let onRename: () -> Void
    let onClearLaps: () -> Void
    let onDelete: () -> Void

    private var language: AppLanguage { settings.language }
    private var accent: Color { Color(hex: stopwatch.colorHex) ?? Theme.cyan }
    private var running: Bool { stopwatch.isRunning }
    private var started: Bool { stopwatch.isStarted }
    private var buttonHeight: CGFloat { CGFloat(44.0 * settings.buttonScale) }
    private var buttonFont: CGFloat { CGFloat(min(17.5, max(10.5, 13.0 * settings.buttonScale))) }
    private var timeHeight: CGFloat { CGFloat(min(132, max(48, 62.0 * settings.fontScale))) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            time
            summary
            controls
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 14)
        .cardSurface(stroke: borderColor)
        .animation(.easeOut(duration: 0.16), value: running)
    }

    private var borderColor: Color {
        if running { return accent.opacity(0.45) }
        if started { return accent.opacity(0.22) }
        return Theme.border
    }

    private var timeColor: Color {
        if running { return accent }
        return accent.opacity(started ? 0.82 : 0.55)
    }

    private var statusText: String {
        if running { return L10n.t("status_running", language) }
        if started { return L10n.t("status_paused", language) }
        return L10n.t("status_ready", language)
    }

    private var statusColor: Color {
        if running { return accent }
        if started { return Theme.amber }
        return Theme.muted
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(String(format: "%02d", index + 1))
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(running ? accent : accent.opacity(started ? 0.82 : 0.68))
                .frame(width: 34, height: 34)
                .background(Circle().fill(accent.opacity(running ? 0.10 : 0.04)))
                .overlay(Circle().stroke(accent.opacity(running ? 0.65 : 0.30), lineWidth: 1))

            VStack(alignment: .leading, spacing: 3) {
                Text(stopwatch.name)
                    .font(.system(size: 16.5, weight: .bold))
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(statusText)
                    .font(.system(size: 10.5, weight: .medium))
                    .tracking(0.5)
                    .foregroundStyle(statusColor)
            }

            Spacer(minLength: 4)

            Menu {
                Button {
                    onMoveUp()
                } label: {
                    Label(L10n.t("move_up", language), systemImage: "arrow.up")
                }
                Button {
                    onMoveDown()
                } label: {
                    Label(L10n.t("move_down", language), systemImage: "arrow.down")
                }
                Button {
                    onColor()
                } label: {
                    Label(L10n.t("font_color", language), systemImage: "paintpalette")
                }
                Button {
                    onRename()
                } label: {
                    Label(L10n.t("rename", language), systemImage: "pencil")
                }
                Button {
                    onClearLaps()
                } label: {
                    Label(L10n.t("clear_laps", language), systemImage: "eraser")
                }
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Label(L10n.t("delete", language), systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: 36, height: 36)
                    .contentShape(Rectangle())
            }
        }
    }

    private var time: some View {
        TimeDisplayView(
            text: TimeFormat.string(from: stopwatch.elapsed(at: now)),
            color: timeColor,
            font: settings.timeFont,
            height: timeHeight
        )
        .padding(.top, 7)
        .contentShape(Rectangle())
        .onTapGesture {
            onShowLaps()
        }
    }

    private var summary: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(lastLapLabel)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .truncationMode(.tail)

            Spacer(minLength: 4)

            Button {
                onShowLaps()
            } label: {
                Text(lapsLabel)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(accent)
                    .padding(.vertical, 2)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 1)
    }

    private var controls: some View {
        HStack(spacing: 7) {
            controlButton(
                title: L10n.t("lap", language),
                enabled: running,
                fill: Color.clear,
                stroke: accent.opacity(0.48),
                textColor: accent,
                action: onLap
            )

            controlButton(
                title: L10n.t("reset", language),
                enabled: started || stopwatch.lapCount > 0,
                fill: Color.clear,
                stroke: Theme.border,
                textColor: Theme.textSoft,
                action: onReset,
                fixedWidth: max(54, buttonHeight * 1.22)
            )

            controlButton(
                title: mainButtonTitle,
                enabled: true,
                fill: running ? Theme.amber : Theme.green,
                stroke: .clear,
                textColor: running ? Color(hex: "#241403")! : Color(hex: "#042018")!,
                action: onToggle,
                strokeWidth: 0
            )
        }
        .padding(.top, 11)
    }

    private var mainButtonTitle: String {
        if running { return L10n.t("pause", language) }
        if started { return L10n.t("resume", language) }
        return L10n.t("start", language)
    }

    private var lastLapLabel: String {
        if stopwatch.lapCount > 0 {
            return L10n.f("last_lap", language,
                          TimeFormat.string(from: stopwatch.lastLapTime))
        }
        return L10n.t("lap_ready", language)
    }

    private var lapsLabel: String {
        if stopwatch.lapCount > 0 {
            return L10n.f("laps_count", language, stopwatch.lapCount) + " ›"
        }
        return L10n.t("view_laps", language)
    }

    @ViewBuilder
    private func controlButton(
        title: String,
        enabled: Bool,
        fill: Color,
        stroke: Color,
        textColor: Color,
        action: @escaping () -> Void,
        fixedWidth: CGFloat? = nil,
        strokeWidth: CGFloat = 1
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: buttonFont, weight: .bold))
                .foregroundStyle(textColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: fixedWidth == nil ? .infinity : nil)
                .frame(width: fixedWidth)
                .frame(height: buttonHeight)
                .background(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(fill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(stroke, lineWidth: strokeWidth)
                )
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.32)
    }
}
