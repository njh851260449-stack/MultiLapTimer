import Foundation

struct Lap: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var number: Int
    var lapTime: TimeInterval
    var totalTime: TimeInterval
}

struct Stopwatch: Identifiable, Codable, Equatable {
    static let defaultColorHex = "#00E5FF"

    var id: UUID = UUID()
    var number: Int
    var name: String
    var colorHex: String = Stopwatch.defaultColorHex
    var accumulated: TimeInterval = 0
    var startedAt: TimeInterval?
    var laps: [Lap] = []
    var lastLapTotal: TimeInterval = 0

    var isRunning: Bool { startedAt != nil }

    var isStarted: Bool { isRunning || accumulated > 0 }

    var lapCount: Int { laps.count }

    var lastLapTime: TimeInterval { laps.last?.lapTime ?? 0 }

    var bestLapTime: TimeInterval? {
        laps.map(\.lapTime).min()
    }

    var worstLapTime: TimeInterval? {
        laps.map(\.lapTime).max()
    }

    func elapsed(at now: TimeInterval) -> TimeInterval {
        let extra = startedAt.map { max(0, now - $0) } ?? 0
        return max(0, accumulated + extra)
    }

    /// 显示名称：留空表示自动命名，会随界面语言实时变化。
    func displayName(_ language: AppLanguage) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return L10n.f("stopwatch_default", language, number)
        }
        return trimmed
    }

    mutating func start(at now: TimeInterval) {
        guard !isRunning else { return }
        startedAt = now
    }

    mutating func pause(at now: TimeInterval) {
        guard isRunning else { return }
        accumulated = elapsed(at: now)
        startedAt = nil
    }

    mutating func checkpoint(at now: TimeInterval) {
        guard isRunning else { return }
        accumulated = elapsed(at: now)
        startedAt = now
    }

    @discardableResult
    mutating func addLap(at now: TimeInterval) -> Lap? {
        guard isRunning else { return nil }
        let total = elapsed(at: now)
        let lapTime = total - lastLapTotal
        guard lapTime > 0 else { return nil }
        let lap = Lap(number: laps.count + 1, lapTime: lapTime, totalTime: total)
        laps.append(lap)
        lastLapTotal = total
        return lap
    }

    mutating func clearLaps(at now: TimeInterval) {
        laps.removeAll()
        lastLapTotal = elapsed(at: now)
    }

    mutating func reset() {
        accumulated = 0
        startedAt = nil
        laps.removeAll()
        lastLapTotal = 0
    }
}
