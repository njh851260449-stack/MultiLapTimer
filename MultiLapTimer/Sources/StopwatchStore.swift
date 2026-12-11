import Foundation
import Combine

final class StopwatchStore: ObservableObject {
    static let maximumStopwatches = 10

    @Published private(set) var stopwatches: [Stopwatch] = []

    private let defaults: UserDefaults
    private let storageKey = "ios.stopwatches.v1"

    private struct Snapshot: Codable {
        var bootID: String
        var items: [Stopwatch]
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    var runningCount: Int {
        stopwatches.filter(\.isRunning).count
    }

    var hasRunning: Bool {
        stopwatches.contains(where: \.isRunning)
    }

    var isAtLimit: Bool {
        stopwatches.count >= Self.maximumStopwatches
    }

    @discardableResult
    func add() -> Bool {
        guard !isAtLimit else { return false }
        let nextNumber = (stopwatches.map(\.number).max() ?? 0) + 1
        stopwatches.append(Stopwatch(number: nextNumber, name: ""))
        save()
        return true
    }

    func remove(id: UUID) {
        stopwatches.removeAll { $0.id == id }
        save()
    }

    func move(id: UUID, by delta: Int) {
        guard let index = stopwatches.firstIndex(where: { $0.id == id }) else { return }
        let target = index + delta
        guard target >= 0, target < stopwatches.count else { return }
        stopwatches.swapAt(index, target)
        save()
    }

    func toggle(id: UUID) {
        update(id: id) { watch in
            let now = MonotonicClock.now()
            if watch.isRunning {
                watch.pause(at: now)
            } else {
                watch.start(at: now)
            }
        }
    }

    @discardableResult
    func lap(id: UUID) -> Lap? {
        var result: Lap?
        update(id: id) { watch in
            result = watch.addLap(at: MonotonicClock.now())
        }
        return result
    }

    func reset(id: UUID) {
        update(id: id) { $0.reset() }
    }

    func clearLaps(id: UUID) {
        update(id: id) { $0.clearLaps(at: MonotonicClock.now()) }
    }

    func rename(id: UUID, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        update(id: id) { $0.name = String(trimmed.prefix(24)) }
    }

    func setColor(id: UUID, hex: String) {
        update(id: id) { $0.colorHex = hex }
    }

    func startAll() {
        let now = MonotonicClock.now()
        for index in stopwatches.indices where !stopwatches[index].isRunning {
            stopwatches[index].start(at: now)
        }
        save()
    }

    @discardableResult
    func lapAll() -> Int {
        let now = MonotonicClock.now()
        var count = 0
        for index in stopwatches.indices where stopwatches[index].isRunning {
            if stopwatches[index].addLap(at: now) != nil {
                count += 1
            }
        }
        if count > 0 {
            save()
        }
        return count
    }

    @discardableResult
    func stopAll() -> Int {
        let now = MonotonicClock.now()
        var count = 0
        for index in stopwatches.indices where stopwatches[index].isRunning {
            stopwatches[index].pause(at: now)
            count += 1
        }
        if count > 0 {
            save()
        }
        return count
    }

    func resetAll() {
        for index in stopwatches.indices {
            stopwatches[index].reset()
        }
        save()
    }

    func checkpointAll() {
        guard hasRunning else { return }
        let now = MonotonicClock.now()
        for index in stopwatches.indices where stopwatches[index].isRunning {
            stopwatches[index].checkpoint(at: now)
        }
        save()
    }

    func save() {
        let snapshot = Snapshot(bootID: MonotonicClock.bootID, items: stopwatches)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: storageKey)
    }

    func shareText(language: AppLanguage) -> String {
        var lines: [String] = [L10n.t("export_header", language)]
        let now = MonotonicClock.now()
        for watch in stopwatches where !watch.laps.isEmpty {
            lines.append("")
            lines.append(
                L10n.f(
                    "export_watch",
                    language,
                    watch.displayName(language),
                    watch.laps.count,
                    TimeFormat.string(from: watch.elapsed(at: now))
                )
            )
            for lap in watch.laps {
                lines.append(
                    L10n.f(
                        "export_lap",
                        language,
                        lap.number,
                        TimeFormat.string(from: lap.lapTime),
                        TimeFormat.string(from: lap.totalTime)
                    )
                )
            }
        }
        return lines.joined(separator: "\n")
    }

    func shareText(for id: UUID, language: AppLanguage) -> String {
        guard let watch = stopwatches.first(where: { $0.id == id }) else { return "" }
        let now = MonotonicClock.now()
        var lines: [String] = [
            L10n.t("export_header", language),
            "",
            L10n.f(
                "export_watch",
                language,
                watch.displayName(language),
                watch.laps.count,
                TimeFormat.string(from: watch.elapsed(at: now))
            )
        ]
        for lap in watch.laps {
            lines.append(
                L10n.f(
                    "export_lap",
                    language,
                    lap.number,
                    TimeFormat.string(from: lap.lapTime),
                    TimeFormat.string(from: lap.totalTime)
                )
            )
        }
        return lines.joined(separator: "\n")
    }

    private func update(id: UUID, _ body: (inout Stopwatch) -> Void) {
        guard let index = stopwatches.firstIndex(where: { $0.id == id }) else { return }
        body(&stopwatches[index])
        save()
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else {
            return
        }
        var items = Array(snapshot.items.prefix(Self.maximumStopwatches))
        let now = MonotonicClock.now()
        let rebooted = snapshot.bootID != MonotonicClock.bootID
        for index in items.indices {
            if items[index].isRunning {
                if rebooted || (items[index].startedAt ?? 0) > now {
                    items[index].startedAt = nil
                }
            }
            items[index].name = Self.normalizedAutoName(items[index].name, number: items[index].number)
        }
        stopwatches = items
    }

    /// 旧版本把当时语言的默认名直接存了下来，这里统一还原成“自动命名”，
    /// 让标题在切换语言后能跟着变。
    private static func normalizedAutoName(_ name: String, number: Int) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        for language in AppLanguage.allCases {
            if trimmed == L10n.f("stopwatch_default", language, number) {
                return ""
            }
        }
        return trimmed
    }
}
