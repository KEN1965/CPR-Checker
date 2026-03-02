import Foundation

struct BPMCalculator {
    static func appendTapAndComputeBPM(
        timestamps: inout [Date],
        now: Date = Date(),
        maxSamples: Int = 8,
        minBPM: Double = 30,
        maxBPM: Double = 240
    ) -> Double? {
        timestamps.append(now)
        if timestamps.count > maxSamples {
            timestamps.removeFirst(timestamps.count - maxSamples)
        }

        guard timestamps.count >= 2 else {
            return nil
        }

        let intervals = zip(timestamps.dropFirst(), timestamps).map { $0.timeIntervalSince($1) }
        let plausibleIntervals = intervals.filter { interval in
            let bpm = 60.0 / max(0.001, interval)
            return bpm >= minBPM && bpm <= maxBPM
        }

        guard !plausibleIntervals.isEmpty else {
            return nil
        }

        let sorted = plausibleIntervals.sorted()
        var filtered = sorted
        if sorted.count >= 4 {
            let q1Index = (sorted.count - 1) / 4
            let q3Index = (sorted.count - 1) * 3 / 4
            let q1 = sorted[q1Index]
            let q3 = sorted[q3Index]
            let iqr = q3 - q1
            let lower = q1 - 1.5 * iqr
            let upper = q3 + 1.5 * iqr
            filtered = sorted.filter { $0 >= max(0.05, lower) && $0 <= upper }
        }

        let usable = filtered.isEmpty ? plausibleIntervals : filtered
        let avg = usable.reduce(0, +) / Double(usable.count)
        let computed = 60.0 / max(0.1, avg)
        return min(maxBPM, max(minBPM, computed))
    }
}
