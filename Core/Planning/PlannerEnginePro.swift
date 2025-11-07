import Foundation
import SwiftData

// MARK: - Exam meta + Day typing + Planning
enum PlannerEnginePro {

    // MARK: Exam meta
    public struct ExamMeta: Sendable, Hashable {
        public let start: Date
        public let durationMinutes: Int
        public var end: Date {
            Calendar.current.date(byAdding: .minute, value: durationMinutes, to: start) ?? start
        }
    }

    // in-memory store keyed by course code, e.g. "CSC111"
    private static var _examMetaStore: [String: ExamMeta] = [:]

    /// Set exam metadata in one shot
    public static func setExamMeta(_ meta: [String: (Date, Int)]) {
        _examMetaStore = meta.mapValues { ExamMeta(start: $0.0, durationMinutes: $0.1) }
    }

    /// Pairs for convenience in UIs (sorted by start)
    public static func examMetaPairs() -> [(String, ExamMeta)] {
        _examMetaStore.map { ($0.key, $0.value) }.sorted { $0.1.start < $1.1.start }
    }

    /// Lookup one course
    public static func examMeta(for courseCode: String) -> ExamMeta? {
        _examMetaStore[courseCode]
    }

    // MARK: Day typing (exam / pre-exam)
    public struct DayType {
        public let isExam: Bool
        public let isPreExam: Bool
    }

    /// Detect if `date` is exam day or pre-exam day for any stored exam
    public static func dayType(for date: Date,
                               tz: TimeZone = TimeZone(identifier: "Africa/Cairo") ?? .current) -> DayType {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let startOfDay = cal.startOfDay(for: date)

        for (_, info) in _examMetaStore {
            let examStart = info.start
            if cal.isDate(startOfDay, inSameDayAs: examStart) {
                return DayType(isExam: true, isPreExam: false)
            }
            if let prev = cal.date(byAdding: .day, value: -1, to: examStart),
               cal.isDate(startOfDay, inSameDayAs: prev) {
                return DayType(isExam: false, isPreExam: true)
            }
        }
        return DayType(isExam: false, isPreExam: false)
    }

    // MARK: Planning — today

    /// Parse "HH:mm" in Cairo TZ and return Date for *today*
    private static func todayAt(_ hhmm: String,
                                tz: TimeZone = TimeZone(identifier: "Africa/Cairo") ?? .current) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let parts = hhmm.split(separator: ":")
        let h = Int(parts.first ?? "0") ?? 0
        let m = Int(parts.dropFirst().first ?? "0") ?? 0
        var comps = cal.dateComponents([.year, .month, .day], from: Date())
        comps.hour = h
        comps.minute = m
        return cal.date(from: comps) ?? Date()
    }

    /// Convenience: start/end of *today* range
    private static func todayRange(tz: TimeZone = TimeZone(identifier: "Africa/Cairo") ?? .current)
    -> (start: Date, end: Date) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz
        let s = cal.startOfDay(for: Date())
        let e = cal.date(byAdding: .day, value: 1, to: s) ?? s
        return (s, e)
    }

    /// Delete auto-generated blocks of *today*. (نُفلتر "Auto:" في الذاكرة لأن hasPrefix غير مدعوم داخل Predicate)
    private static func purgeAutoBlocksToday(context: ModelContext) throws {
        let (s, e) = todayRange()
        let fetch = FetchDescriptor<PlanBlock>(predicate: #Predicate {
            $0.start >= s && $0.start < e
        })
        let blocks = try (try? context.fetch(fetch)) ?? []
        for b in blocks where b.taskTitle.hasPrefix("Auto:") {
            context.delete(b)
        }
        try context.save()
    }

    /// Returns the distinct course codes we know about from exam meta
    private static func knownCourses() -> [String] {
        Array(_examMetaStore.keys).sorted()
    }

    /// Build titles with a light priority toward nearest exams
    private static func buildAutoTitles(from courses: [String]) -> [String] {
        let topics = ["theory", "problems", "revision", "reading", "error-proofing"]
        let sorted = courses.sorted {
            let a = _examMetaStore[$0]?.start ?? .distantFuture
            let b = _examMetaStore[$1]?.start ?? .distantFuture
            return a < b
        }
        var titles: [String] = []
        for c in sorted {
            for t in topics { titles.append("Auto: \(c) — \(t)") }
        }
        if titles.isEmpty { titles = topics.map { "Auto: Study — \($0)" } }
        return titles
    }

    /// Main plan API used by UI
    @discardableResult
    public static func planToday(context: ModelContext,
                                 morningStart: String,
                                 eveningStart: String,
                                 totalMinutes: Int,
                                 sliceMinutes: Int) throws -> Int {
        try purgeAutoBlocksToday(context: context)

        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        let dayStart = todayAt(morningStart, tz: tz)
        let dayEnd = todayAt(eveningStart, tz: tz)

        let titles = buildAutoTitles(from: knownCourses())
        var created = 0
        var cursor = dayStart
        var remaining = max(0, totalMinutes)

        while remaining > 0 && cursor < dayEnd {
            let thisSlice = min(sliceMinutes, remaining)
            let next = Calendar.current.date(byAdding: .minute, value: thisSlice, to: cursor) ?? cursor
            let title = titles.isEmpty ? "Auto: Study" : titles[created % titles.count]

            let block = PlanBlock(
                taskTitle: title,
                start: cursor,
                end: next,
                statusRaw: "planned",
                deferReasonRaw: nil,
                actualMinutes: nil,
                focusScore: nil,
                interruptions: 0,
                notes: nil
            )

            context.insert(block)
            created += 1
            remaining -= thisSlice
            cursor = next
        }

        try context.save()
        return created
    }

    // Optional: sprint plan for N days (used by SprintPlannerSheet)
    @discardableResult
    public static func planSprint(context: ModelContext,
                                  startDay: Date,
                                  days: Int,
                                  morningStart: String,
                                  eveningStart: String,
                                  totalMinutes: Int,
                                  sliceMinutes: Int) throws -> Int {
        var total = 0
        var cal = Calendar(identifier: .gregorian)
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        cal.timeZone = tz

        for i in 0..<max(0, days) {
            let day = cal.date(byAdding: .day, value: i, to: startDay) ?? startDay

            func at(_ hhmm: String) -> Date {
                let parts = hhmm.split(separator: ":")
                let h = Int(parts.first ?? "0") ?? 0
                let m = Int(parts.dropFirst().first ?? "0") ?? 0
                var comps = cal.dateComponents([.year, .month, .day], from: day)
                comps.hour = h; comps.minute = m
                return cal.date(from: comps) ?? day
            }

            // purge auto blocks for that calendar day
            let s = cal.startOfDay(for: day)
            let e = cal.date(byAdding: .day, value: 1, to: s) ?? s
            let fetch = FetchDescriptor<PlanBlock>(predicate: #Predicate {
                $0.start >= s && $0.start < e
            })
            let todays = try (try? context.fetch(fetch)) ?? []
            for b in todays where b.taskTitle.hasPrefix("Auto:") { context.delete(b) }

            var created = 0
            var cursor = at(morningStart)
            let end = at(eveningStart)
            var remaining = max(0, totalMinutes)

            let titles = buildAutoTitles(from: knownCourses())

            while remaining > 0 && cursor < end {
                let thisSlice = min(sliceMinutes, remaining)
                let next = cal.date(byAdding: .minute, value: thisSlice, to: cursor) ?? cursor
                let title = titles.isEmpty ? "Auto: Study" : titles[created % titles.count]
                let block = PlanBlock(
                    taskTitle: title,
                    start: cursor,
                    end: next,
                    statusRaw: "planned",
                    deferReasonRaw: nil,
                    actualMinutes: nil,
                    focusScore: nil,
                    interruptions: 0,
                    notes: nil
                )
                context.insert(block)
                created += 1
                remaining -= thisSlice
                cursor = next
            }
            total += created
        }
        try context.save()
        return total
    }
}
