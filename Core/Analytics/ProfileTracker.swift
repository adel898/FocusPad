import Foundation

/// تخزين تحليلات خفيف يعتمد على UserDefaults إلى أن نربطه بـ SwiftData PerformanceProfile
@MainActor
final class ProfileTracker {
    static let shared = ProfileTracker()
    private init() { load() }

    struct CourseProfile: Codable {
        var courseCode: String
        var mastery: Double        // 0...1
        var confidence: Double     // 0...1
        var totalMinutes: Int
        var logsCount: Int
        var lastLogAt: Date?
        var avoidance: Double      // 0...1
    }

    private(set) var courses: [String: CourseProfile] = [:] // key = code.uppercased()
    private let storeKey = "fp.profile.v1"

    // MARK: - Priming (seed)
    func prime(courseCode raw: String, masteryPct: Int, confidencePct: Int, avoidancePct: Int) {
        let code = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        var p = courses[code] ?? CourseProfile(courseCode: code, mastery: 0, confidence: 0.5, totalMinutes: 0, logsCount: 0, lastLogAt: nil, avoidance: 0.5)
        p.mastery = clamp01(Double(masteryPct) / 100.0)
        p.confidence = clamp01(Double(confidencePct) / 100.0)
        p.avoidance = clamp01(Double(avoidancePct) / 100.0)
        courses[code] = p
        save()
    }

    /// تحديث بعد حفظ Log (القيم دلتا -1...+1)
    func updateAfterLog(courseCode raw: String?, deltaCoverage: Double, deltaConfidence: Double, minutes: Int? = nil) {
        let code = (raw?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()).flatMap { $0.isEmpty ? nil : $0 } ?? "GEN"
        var p = courses[code] ?? CourseProfile(courseCode: code, mastery: 0.0, confidence: 0.5, totalMinutes: 0, logsCount: 0, lastLogAt: nil, avoidance: 0.5)

        let covBoost = clamp01(0.5 + deltaCoverage * 0.5)
        let confBoost = clamp01(0.5 + deltaConfidence * 0.5)

        p.mastery = ema(old: p.mastery, new: covBoost, alpha: 0.25)
        p.confidence = ema(old: p.confidence, new: confBoost, alpha: 0.25)

        if let m = minutes { p.totalMinutes += max(0, m) }

        p.avoidance = max(0.0, p.avoidance - 0.2)
        p.logsCount += 1
        p.lastLogAt = .now

        courses[code] = p
        save()
    }

    func refreshAvoidance() {
        let now = Date()
        var changed = false
        for (code, var p) in courses {
            if let last = p.lastLogAt {
                let days = max(0, Int(now.timeIntervalSince(last) / 86_400.0))
                let added = Double(days) * 0.05
                let newVal = clamp01(p.avoidance + added)
                if abs(newVal - p.avoidance) > .ulpOfOne {
                    p.avoidance = newVal
                    courses[code] = p
                    changed = true
                }
            } else {
                let newVal = clamp01(p.avoidance + 0.02)
                if abs(newVal - p.avoidance) > .ulpOfOne {
                    p.avoidance = newVal
                    courses[code] = p
                    changed = true
                }
            }
        }
        if changed { save() }
    }

    struct Summary: Hashable {
        let courseCode: String
        let masteryPct: Int
        let confidencePct: Int
        let avoidancePct: Int
        let totalMinutes: Int
        let lastLogAt: Date?
    }

    func summariesSorted() -> [Summary] {
        refreshAvoidance()
        return courses.values
            .map { p in
                Summary(courseCode: p.courseCode,
                        masteryPct: Int((p.mastery * 100).rounded()),
                        confidencePct: Int((p.confidence * 100).rounded()),
                        avoidancePct: Int((p.avoidance * 100).rounded()),
                        totalMinutes: p.totalMinutes,
                        lastLogAt: p.lastLogAt)
            }
            .sorted { a, b in
                if a.avoidancePct != b.avoidancePct { return a.avoidancePct > b.avoidancePct }
                if a.masteryPct != b.masteryPct { return a.masteryPct < b.masteryPct }
                return a.courseCode < b.courseCode
            }
    }

    // Storage
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storeKey) else { return }
        if let decoded = try? JSONDecoder().decode([String: CourseProfile].self, from: data) {
            self.courses = decoded
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(courses) {
            UserDefaults.standard.set(data, forKey: storeKey)
        }
    }

    // Helpers
    private func clamp01(_ x: Double) -> Double { min(1.0, max(0.0, x)) }
    private func ema(old: Double, new: Double, alpha: Double) -> Double {
        old * (1 - alpha) + new * alpha
    }
}
