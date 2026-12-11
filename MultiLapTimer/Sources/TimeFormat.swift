import Foundation

enum TimeFormat {
    static func string(from interval: TimeInterval) -> String {
        let total = max(0, Int((interval * 1000.0).rounded(.down)))
        let hours = total / 3_600_000
        let minutes = (total / 60_000) % 60
        let seconds = (total / 1_000) % 60
        let millis = total % 1_000
        return String(format: "%02d:%02d:%02d.%03d", hours, minutes, seconds, millis)
    }
}
