import SwiftUI
import Combine
import UIKit

struct ContentView: View {
    @ObservedObject var store: StopwatchStore
    @ObservedObject var settings: AppSettings
    @Environment(\.scenePhase) private var scenePhase

    @State private var showSettings = false
    @State private var showLanguage = false
    @State private var showLimitAlert = false
    @State private var showResetAll = false
    @State private var infoContent: InfoContent?
    @State private var lapTarget: Stopwatch?
    @State private var colorTarget: Stopwatch?
    @State private var renameTarget: Stopwatch?
    @State private var renameText = ""
    @State private var deleteTarget: Stopwatch?
    @State private var resetTarget: Stopwatch?

    private var language: AppLanguage { settings.language }

    var body: some View {
        ZStack {
            Theme.screenGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Rectangle().fill(Theme.borderSoft).frame(height: 0.7)
                content
                Rectangle().fill(Theme.borderSoft).frame(height: 0.7)
                footer
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: scenePhase) { phase in
            UIApplication.shared.isIdleTimerDisabled = phase == .active
            if phase != .active {
                store.checkpointAll()
                store.save()
            }
        }
        .onReceive(Timer.publish(every: 10, on: .main, in: .common).autoconnect()) { _ in
            store.checkpointAll()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(settings: settings)
        }
        .sheet(isPresented: $showLanguage) {
            LanguageView(settings: settings)
        }
        .sheet(item: $lapTarget) { target in
            LapListView(store: store, stopwatchID: target.id, settings: settings)
        }
        .sheet(item: $colorTarget) { target in
            ColorPickerView(
                stopwatch: target,
                settings: settings,
                onSave: { hex in
                    store.setColor(id: target.id, hex: hex)
                }
            )
        }
        .sheet(item: $infoContent) { content in
            InfoView(title: content.title, bodyText: content.body, language: language)
        }
        .alert(isPresented: $showResetAll) {
            Alert(
                title: Text(L10n.t("reset_all_title", language)),
                message: Text(L10n.t("reset_all_message", language)),
                primaryButton: .destructive(Text(L10n.t("reset", language))) {
                    store.resetAll()
                },
                secondaryButton: .cancel(Text(L10n.t("cancel", language)))
            )
        }
        .alert(
            Text(L10n.t("rename_title", language)),
            isPresented: Binding(
                get: { renameTarget != nil },
                set: { if !$0 { renameTarget = nil } }
            )
        ) {
            TextField(L10n.t("name_hint", language), text: $renameText)
            Button(L10n.t("cancel", language), role: .cancel) {
                renameTarget = nil
            }
            Button(L10n.t("save", language)) {
                if let target = renameTarget {
                    store.rename(id: target.id, name: renameText)
                }
                renameTarget = nil
            }
        } message: {
            Text(L10n.t("rename_title", language))
        }
        .alert(
            Text(L10n.t("delete_title", language)),
            isPresented: Binding(
                get: { deleteTarget != nil },
                set: { if !$0 { deleteTarget = nil } }
            ),
            presenting: deleteTarget
        ) { target in
            Button(L10n.t("delete", language), role: .destructive) {
                store.remove(id: target.id)
                deleteTarget = nil
            }
            Button(L10n.t("cancel", language), role: .cancel) {
                deleteTarget = nil
            }
        } message: { target in
            Text(L10n.f("delete_message", language, target.name))
        }
        .alert(
            Text(L10n.t("reset_title", language)),
            isPresented: Binding(
                get: { resetTarget != nil },
                set: { if !$0 { resetTarget = nil } }
            ),
            presenting: resetTarget
        ) { target in
            Button(L10n.t("reset", language), role: .destructive) {
                store.reset(id: target.id)
                resetTarget = nil
            }
            Button(L10n.t("cancel", language), role: .cancel) {
                resetTarget = nil
            }
        } message: { target in
            Text(L10n.f("reset_message", language, target.name))
        }
        .alert(Text(L10n.t("max_reached", language)), isPresented: $showLimitAlert) {
            Button(L10n.t("close", language), role: .cancel) {}
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.t("brand_kicker", language))
                        .font(.system(size: 9.5, weight: .medium))
                        .tracking(2.2)
                        .foregroundStyle(Theme.cyan)
                    Text(settings.headerTitle)
                        .font(.system(size: 21.5, weight: .bold))
                        .foregroundStyle(Theme.text)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }

                Spacer(minLength: 4)

                Button {
                    if !store.add(language: language) {
                        showLimitAlert = true
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(Color(hex: "#032027")!)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Theme.cyan))
                }
                .buttonStyle(.plain)
                .opacity(store.isAtLimit ? 0.42 : 1.0)
                .accessibilityLabel(L10n.t("add_stopwatch", language))

                Menu {
                    Button {
                        store.startAll()
                    } label: {
                        Label(L10n.t("menu_all_start", language), systemImage: "play.fill")
                    }
                    Button {
                        store.lapAll()
                    } label: {
                        Label(L10n.t("menu_all_lap", language), systemImage: "flag.fill")
                    }
                    Button {
                        store.stopAll()
                    } label: {
                        Label(L10n.t("menu_all_stop", language), systemImage: "pause.fill")
                    }
                    Button(role: .destructive) {
                        showResetAll = true
                    } label: {
                        Label(L10n.t("menu_all_reset", language), systemImage: "arrow.counterclockwise")
                    }

                    Divider()

                    ShareLink(item: store.shareText(language: language)) {
                        Label(L10n.t("menu_export", language), systemImage: "square.and.arrow.up")
                    }

                    Button {
                        showSettings = true
                    } label: {
                        Label(L10n.t("display_settings", language), systemImage: "slider.horizontal.3")
                    }
                    Button {
                        showLanguage = true
                    } label: {
                        Label(L10n.t("language", language), systemImage: "globe")
                    }

                    Divider()

                    Button {
                        infoContent = InfoContent(
                            title: L10n.t("help_title", language),
                            body: L10n.t("help_body", language)
                        )
                    } label: {
                        Label(L10n.t("menu_help", language), systemImage: "questionmark.circle")
                    }
                    Button {
                        infoContent = InfoContent(
                            title: L10n.t("about_title", language),
                            body: L10n.t("about_body", language)
                        )
                    } label: {
                        Label(L10n.t("menu_about", language), systemImage: "info.circle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.textSoft)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color(hex: "#0E171E")!)
                                .overlay(Circle().stroke(Theme.border, lineWidth: 1))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n.t("more", language))
            }

            HStack(spacing: 8) {
                Text(L10n.f("count_format", language, store.stopwatches.count))
                    .font(.system(size: 10.5))
                    .foregroundStyle(Theme.muted)

                Spacer()

                Text(
                    store.runningCount > 0
                        ? L10n.f("running_format", language, store.runningCount)
                        : L10n.t("screen_awake_badge", language)
                )
                .font(.system(size: 9.5, weight: .medium))
                .tracking(0.4)
                .foregroundStyle(store.runningCount > 0 ? Theme.cyan : Theme.green)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(
                        (store.runningCount > 0 ? Theme.cyan : Theme.green).opacity(0.10)
                    )
                )
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 11)
    }

    @ViewBuilder
    private var content: some View {
        if store.stopwatches.isEmpty {
            emptyState
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if store.hasRunning {
            TimelineView(.periodic(from: .now, by: 1.0 / 30.0)) { _ in
                cardList(now: MonotonicClock.now())
            }
        } else {
            cardList(now: MonotonicClock.now())
        }
    }

    private func cardList(now: TimeInterval) -> some View {
        ScrollView {
            LazyVStack(spacing: 11) {
                ForEach(store.stopwatches.indices, id: \.self) { index in
                    card(for: store.stopwatches[index], index: index, now: now)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 11)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
    }

    private func card(for watch: Stopwatch, index: Int, now: TimeInterval) -> some View {
        StopwatchCardView(
            stopwatch: watch,
            index: index,
            now: now,
            settings: settings,
            onToggle: { store.toggle(id: watch.id) },
            onLap: { store.lap(id: watch.id) },
            onReset: { resetTarget = watch },
            onShowLaps: { lapTarget = watch },
            onMoveUp: { store.move(id: watch.id, by: -1) },
            onMoveDown: { store.move(id: watch.id, by: 1) },
            onColor: { colorTarget = watch },
            onRename: {
                renameText = watch.name
                renameTarget = watch
            },
            onClearLaps: { store.clearLaps(id: watch.id) },
            onDelete: { deleteTarget = watch }
        )
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "stopwatch")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(Theme.cyan)
                .padding(.bottom, 4)

            Text(L10n.t("empty_title", language))
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.text)

            Text(L10n.t("empty_body", language))
                .font(.system(size: 12))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button {
                if !store.add(language: language) {
                    showLimitAlert = true
                }
            } label: {
                Text(L10n.t("add_stopwatch", language))
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(hex: "#032027")!)
                    .frame(width: 190, height: 47)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(Theme.cyan)
                    )
            }
            .buttonStyle(.plain)
            .padding(.top, 8)

            Text(L10n.t("empty_hint", language))
                .font(.system(size: 9.5))
                .foregroundStyle(Theme.muted)
        }
        .padding(24)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Circle().fill(Theme.cyan).frame(width: 5, height: 5)
            Text(
                [L10n.t("footer_precision", language),
                 L10n.t("footer_awake", language),
                 L10n.t("footer_limit", language)]
                    .joined(separator: "   Ã‚Â·   ")
            )
            .font(.system(size: 9.2))
            .foregroundStyle(Theme.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            Spacer(minLength: 4)
            Text("v2.1.0")
                .font(.system(size: 9.2, design: .monospaced))
                .foregroundStyle(Color(hex: "#53636C")!)
        }
        .padding(.horizontal, 18)
        .frame(height: 46)
        .background(Color(hex: "#070B0E")!)
    }
}

private struct InfoContent: Identifiable {
    let id = UUID()
    let title: String
    let body: String
}

struct InfoView: View {
    let title: String
    let bodyText: String
    let language: AppLanguage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Theme.screenGradient.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.text)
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

                ScrollView {
                    Text(bodyText)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSoft)
                        .lineSpacing(5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Button {
                    dismiss()
                } label: {
                    Text(L10n.t("close", language))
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
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color(hex: "#0B1117")!)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color(hex: "#23343F")!, lineWidth: 1)
                    )
            )
            .padding(18)
        }
    }
}
