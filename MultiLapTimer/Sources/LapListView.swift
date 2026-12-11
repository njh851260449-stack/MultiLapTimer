import SwiftUI
import Foundation

struct LapListView: View {
    @ObservedObject var store: StopwatchStore
    let stopwatchID: UUID
    @ObservedObject var settings: AppSettings

    @Environment(\.dismiss) private var dismiss
    @State private var showClearConfirmation = false

    private var language: AppLanguage { settings.language }

    var body: some View {
        ZStack {
            Theme.screenGradient.ignoresSafeArea()

            if let watch = stopwatch {
                content(watch)
            } else {
                Text(L10n.t("empty_title", language))
                    .foregroundStyle(Theme.muted)
            }
        }
        .alert(
            L10n.t("clear_laps_title", language),
            isPresented: $showClearConfirmation
        ) {
            Button(L10n.t("clear", language), role: .destructive) {
                store.clearLaps(id: stopwatchID)
            }
            Button(L10n.t("cancel", language), role: .cancel) {}
        } message: {
            if let watch = stopwatch {
                Text(L10n.f("clear_laps_message", language, watch.displayName(language)))
            }
        }
    }

    private var stopwatch: Stopwatch? {
        store.stopwatches.first { $0.id == stopwatchID }
    }

    @ViewBuilder
    private func content(_ watch: Stopwatch) -> some View {
        VStack(spacing: 0) {
            header(watch)

            TimelineView(.periodic(from: .now, by: 1.0 / 10.0)) { _ in
                scrollingContent(watch, now: MonotonicClock.now())
            }

            HStack(spacing: 9) {
                Button {
                    showClearConfirmation = true
                } label: {
                    Text(L10n.t("clear", language))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Theme.red.opacity(0.45), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .disabled(watch.laps.isEmpty)
                .opacity(watch.laps.isEmpty ? 0.32 : 1)

                ShareLink(item: store.shareText(for: stopwatchID, language: language)) {
                    Text(L10n.t("share", language))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color(hex: "#032027")!)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Theme.cyan)
                        )
                }
                .buttonStyle(.plain)
                .disabled(watch.laps.isEmpty)
                .opacity(watch.laps.isEmpty ? 0.32 : 1)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
    }

    private func scrollingContent(_ watch: Stopwatch, now: TimeInterval) -> some View {
        ScrollView {
            VStack(spacing: 12) {
                stats(watch, now: now)
                table(watch)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
        }
    }

    private func header(_ watch: Stopwatch) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(L10n.t("laps_dialog_title", language))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.text)
                Text(L10n.f("laps_dialog_subtitle", language, watch.displayName(language), watch.laps.count))
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.muted)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Theme.panel))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 14)
    }

    private func stats(_ watch: Stopwatch, now: TimeInterval) -> some View {
        HStack(spacing: 6) {
            statTile(
                L10n.t("best_mark", language),
                value: watch.bestLapTime.map { TimeFormat.string(from: $0) } ?? "--:--:--.---",
                color: Theme.green
            )
            statTile(
                L10n.t("worst_mark", language),
                value: watch.worstLapTime.map { TimeFormat.string(from: $0) } ?? "--:--:--.---",
                color: Theme.amber
            )
            statTile(
                L10n.t("total_time", language),
                value: TimeFormat.string(from: watch.elapsed(at: now)),
                color: Theme.cyan
            )
        }
    }

    private func statTile(_ label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 9.5))
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(hex: "#080D12")!)
        )
    }

    private func table(_ watch: Stopwatch) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(L10n.t("lap_index", language))
                    .frame(width: 38, alignment: .leading)
                Text(L10n.t("lap_time", language))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                Text(L10n.t("total_time", language))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .font(.system(size: 9.5, weight: .medium))
            .tracking(0.6)
            .foregroundStyle(Theme.muted)
            .padding(.horizontal, 9)
            .padding(.bottom, 6)

            if watch.laps.isEmpty {
                VStack(spacing: 4) {
                    Text(L10n.t("laps_empty", language))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(hex: "#080D12")!)
                )
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(watch.laps.enumerated()), id: \.element.id) { pair in
                        lapRow(
                            pair.element,
                            index: pair.offset,
                            best: watch.bestLapTime,
                            worst: watch.worstLapTime
                        )
                    }
                }
            }
        }
    }

    private func lapRow(_ lap: Lap, index: Int, best: TimeInterval?,
                        worst: TimeInterval?) -> some View {
        let isBest = best == lap.lapTime
        let isWorst = !isBest && worst == lap.lapTime
        return HStack {
            Text(String(format: "%02d", lap.number))
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundStyle(isBest ? Theme.green : (isWorst ? Theme.amber : Theme.muted))
                .frame(width: 38, alignment: .leading)
            Text(TimeFormat.string(from: lap.lapTime))
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(isBest ? Theme.green : (isWorst ? Theme.amber : Theme.text))
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(TimeFormat.string(from: lap.totalTime))
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(Theme.textSoft)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(height: 39)
        .padding(.horizontal, 9)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(index % 2 == 1 ? Color(hex: "#0D151C")! : Color.clear)
        )
    }
}
