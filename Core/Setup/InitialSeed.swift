import Foundation
import SwiftData

enum InitialSeed {
    /// استدعِها مرة واحدة بعد التثبيت
    @MainActor
    static func run(context: ModelContext) {
        // 1) Prime ProfileTracker بالقيم الابتدائية
        let p = ProfileTracker.shared
        p.prime(courseCode: "CSC111", masteryPct: 30, confidencePct: 40, avoidancePct: 70)
        p.prime(courseCode: "INT111", masteryPct: 45, confidencePct: 55, avoidancePct: 40)
        p.prime(courseCode: "CVL221", masteryPct: 45, confidencePct: 55, avoidancePct: 50)
        p.prime(courseCode: "CVL282", masteryPct: 65, confidencePct: 70, avoidancePct: 20)
        p.prime(courseCode: "CVL281", masteryPct: 50, confidencePct: 55, avoidancePct: 40)
        p.prime(courseCode: "MTH214", masteryPct: 45, confidencePct: 50, avoidancePct: 55)

        // 2) حفظ تواريخ و"مدد" الميدترم بالدقائق
        PlannerEnginePro.setExamMeta([
            "CSC111": (date("2025-11-08 08:30"), 90),   // 08:30–10:00
            "INT111": (date("2025-11-10 08:30"), 120),  // 08:30–10:30
            "CVL221": (date("2025-11-10 12:30"), 120),  // 12:30–14:30
            "CVL281": (date("2025-11-12 08:30"), 120),  // 08:30–10:30
            "CVL282": (date("2025-11-13 15:00"), 120),  // 15:00–17:00
            "MTH214": (date("2025-11-18 08:30"), 120)   // 08:30–10:30
        ])

        // 3) تنظيف أي PlanBlocks ديمو قديمة
        let fetch = FetchDescriptor<PlanBlock>()
        if let blocks = try? context.fetch(fetch) {
            for b in blocks where b.taskTitle.hasPrefix("Demo:") { context.delete(b) }
            try? context.save()
        }
    }

    private static func date(_ local: String) -> Date {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(identifier: "Africa/Cairo")
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.date(from: local) ?? .now
    }
}
