import Foundation
import SwiftData

public enum PlannerEngineSprint {
    // Cairo timezone + Gregorian calendar لضبط اليوم والساعات
    private static let tz = TimeZone(identifier: "Africa/Cairo") ?? .current
    private static var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = tz
        return c
    }

    /// يبني Date من "HH:mm" في يوم معيّن
    private static func time(_ hhmm: String, on day: Date) -> Date {
        let parts = hhmm.split(separator: ":")
        var comps = cal.dateComponents([.year, .month, .day], from: day)
        if parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) {
            comps.hour = h; comps.minute = m
        }
        return cal.date(from: comps) ?? day
    }

    @discardableResult
    public static func planToday(
        context: ModelContext,
        morningStart: String,
        eveningStart: String,
        totalMinutes: Int,
        sliceMinutes: Int = 50
    ) -> Int {
        let today = cal.startOfDay(for: Date())
        return plan(referenceDay: today,
                    context: context,
                    morningStart: morningStart,
                    eveningStart: eveningStart,
                    totalMinutes: totalMinutes,
                    sliceMinutes: sliceMinutes)
    }

    /// يولِّد شرائح دراسة تلقائيًا بين الصباح والمساء حتى استهلاك الميزانية
    @discardableResult
    public static func plan(
        referenceDay: Date,
        context: ModelContext,
        morningStart: String,
        eveningStart: String,
        totalMinutes: Int,
        sliceMinutes: Int = 50
    ) -> Int {
        guard totalMinutes > 0, sliceMinutes > 0 else { return 0 }

        let dayStart = cal.startOfDay(for: referenceDay)
        let start    = time(morningStart, on: dayStart)
        let evening  = time(eveningStart, on: dayStart)
        guard start < evening else { return 0 }

        let byBudget = cal.date(byAdding: .minute, value: totalMinutes, to: start) ?? evening
        let hardEnd  = min(byBudget, evening)

        var cursor = start
        var created = 0
        var idx = 1

        while cursor < hardEnd {
            let next = min(hardEnd, cal.date(byAdding: .minute, value: sliceMinutes, to: cursor)!)
            let title = "Auto • Study \(idx)"; idx += 1

            // ✅ استدعاء صحيح: نمرر kind كنوعي أو نتركه nil
            let block = PlanBlock(
                taskTitle: title,
                kind: nil, // ممكن لاحقًا نستنتج النوع من التحليلات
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
            cursor = next
        }
        return created
    }
}
