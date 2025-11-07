import Foundation

extension PlannerEnginePro {

    // شكل موحّد لبيانات الامتحان
    struct ExamInfo: Equatable {
        let courseCode: String
        let start: Date
    }

    // مخزن داخلي بسيط في الذاكرة
    private static var _examMeta: [ExamInfo] = []

    /// تُستخدم في InitialSeed لضخ جميع الامتحانات دفعة واحدة
    static func setExamMeta(_ items: [(String, Date)]) {
        _examMeta = items.map { ExamInfo(courseCode: $0.0, start: $0.1) }
    }

    /// إرجاع الأزواج (كود المقرر، وقت البدء) للاستخدامات الأخرى
    static func examPairs() -> [(String, Date)] {
        _examMeta.map { ($0.courseCode, $0.start) }
    }

    /// إيجاد امتحان نفس اليوم
    static func exam(on date: Date, in timeZoneID: String = "Africa/Cairo") -> ExamInfo? {
        let tz = TimeZone(identifier: timeZoneID) ?? .current
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        let day = cal.startOfDay(for: date)
        return _examMeta.first { info in
            cal.isDate(info.start, inSameDayAs: day)
        }
    }

    /// هل اليوم السابق هو يوم الامتحان (مفيد لبانر التحذير قبل الامتحان)
    static func isPreExamDay(_ date: Date, in timeZoneID: String = "Africa/Cairo") -> ExamInfo? {
        let tz = TimeZone(identifier: timeZoneID) ?? .current
        var cal = Calendar(identifier: .gregorian); cal.timeZone = tz
        let day = cal.startOfDay(for: date)
        guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { return nil }
        return _examMeta.first { info in
            cal.isDate(info.start, inSameDayAs: prev)
        }
    }
}

