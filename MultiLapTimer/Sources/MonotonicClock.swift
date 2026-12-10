import Foundation
import Darwin

/// Monotonic clock that keeps counting while the device is asleep.
enum MonotonicClock {
    private static let timebase: mach_timebase_info_data_t = {
        var info = mach_timebase_info_data_t()
        _ = mach_timebase_info(&info)
        return info
    }()

    static func now() -> TimeInterval {
        let ticks = mach_continuous_time()
        let nanoseconds = Double(ticks) * Double(timebase.numer) / Double(timebase.denom)
        return nanoseconds / 1_000_000_000.0
    }

    /// Changes after a device reboot, so persisted running timers can be paused safely.
    static var bootID: String {
        var value = timeval()
        var size = MemoryLayout<timeval>.stride
        let result = sysctlbyname("kern.boottime", &value, &size, nil, 0)
        guard result == 0 else { return "unknown" }
        return "\(value.tv_sec).\(value.tv_usec)"
    }
}
