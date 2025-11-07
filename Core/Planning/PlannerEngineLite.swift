import Foundation
import SwiftData

/// نسخة خفيفة لأوامر التهيئة/الديمو. لا تعتمد عليها الشاشات، لكنها تُبنِي بدون أخطاء.
public enum PlannerEngineLite {}

public extension PlannerEngineLite {

    /// يزرع بلوكات ديمو بسيطة لليوم الحالي (بتوقيت القاهرة) باستخدام
    /// الـ initializer الحديث لـ PlanBlock (الذي يقبل kind: StudyKind?)
    @discardableResult
    static func seedDemoBlocks(context: ModelContext) throws -> Int {
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz

        let startOfDay = cal.startOfDay(for: Date())

        func hhmm(_ hour: Int, _ minute: Int) -> Date {
            var comps = cal.dateComponents([.year, .month, .day], from: startOfDay)
            comps.hour = hour
            comps.minute = minute
            return cal.date(from: comps) ?? startOfDay
        }

        // احذف أي ديمو قديم أولًا (اختياري)
        let fetch = FetchDescriptor<PlanBlock>()
        if let blocks = try? context.fetch(fetch) {
            for b in blocks where b.taskTitle.hasPrefix("Demo:") {
                context.delete(b)
            }
        }

        // أمثلة ديمو متسقة مع الـ API الجديدة
        let items: [(title: String, kind: StudyKind, s: Date, e: Date)] = [
            ("Demo: CVL281 — Problems", .problems, hhmm(16, 0), hhmm(16, 50)),
            ("Demo: CSC111 — Reading",  .reading,  hhmm(17, 0), hhmm(17, 50))
        ]

        var created = 0
        for it in items {
            let block = PlanBlock(
                taskTitle: it.title,
                kind: it.kind,                 // ← نستخدم المهيّئ المريح (يحوِّل داخليًا إلى kindRaw)
                start: it.s,
                end: it.e,
                statusRaw: "planned",
                deferReasonRaw: nil,
                actualMinutes: nil,
                focusScore: nil,
                interruptions: 0,
                notes: nil
            )
            context.insert(block)
            created += 1
        }

        try context.save()
        return created
    }

    /// بديل بسيط للتخطيط (اختياري – غير مُستخدم)، يضيف شريحة واحدة الآن.
    @discardableResult
    static func quickPlanOne(context: ModelContext,
                             title: String = "Quick Study",
                             kind: StudyKind = .reading,
                             minutes: Int = 45) throws -> Int {
        let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz

        let start = Date()
        guard let end = cal.date(byAdding: .minute, value: max(5, minutes), to: start) else { return 0 }

        let block = PlanBlock(
            taskTitle: title,
            kind: kind,
            start: start,
            end: end,
            statusRaw: "planned",
            deferReasonRaw: nil,
            actualMinutes: nil,
            focusScore: nil,
            interruptions: 0,
            notes: nil
        )
        context.insert(block)
        try context.save()
        return 1
    }
}
