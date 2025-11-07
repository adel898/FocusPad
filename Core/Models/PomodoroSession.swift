// Core/Models/PomodoroSession.swift
import Foundation
import SwiftData

/// جلسة تركيز (Pomodoro+) قابلة للتكيّف مع جودة الأداء
@Model
final class PomodoroSession {
    // إشارات نصية بدلاً من علاقات الآن (نتفادى كسر البناء)
    var taskTitleHint: String?     // مثال: "CVL281 — Problems Drill"
    var planBlockIdHint: String?   // يمكن لاحقاً تخزين UUID كنص
    var courseCode: String?
    var topicHint: String?

    // إعدادات/نتائج الجلسة
    var lengthMinutes: Int         // الطول المخطط
    var completed: Bool            // هل اكتملت الجلسة أم توقفت مبكراً؟
    var breaksTaken: Int           // عدد الاستراحات خلال الجلسة
    var interruptions: Int         // عدد المقاطعات المسجّلة
    var qualityScore: Double?      // 0..1 تقييم ذاتي سريع

    // أوقات
    var startedAt: Date
    var endedAt: Date?

    // ملاحظات قصيرة اختيارية
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        taskTitleHint: String? = nil,
        planBlockIdHint: String? = nil,
        courseCode: String? = nil,
        topicHint: String? = nil,
        lengthMinutes: Int = 25,
        completed: Bool = false,
        breaksTaken: Int = 0,
        interruptions: Int = 0,
        qualityScore: Double? = nil,
        startedAt: Date = .now,
        endedAt: Date? = nil,
        notes: String? = nil
    ) {
        self.taskTitleHint = taskTitleHint
        self.planBlockIdHint = planBlockIdHint
        self.courseCode = courseCode
        self.topicHint = topicHint
        self.lengthMinutes = lengthMinutes
        self.completed = completed
        self.breaksTaken = breaksTaken
        self.interruptions = interruptions
        self.qualityScore = qualityScore
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    // مدة التنفيذ الفعلية بالدقائق (إن وُجد endedAt)
    var actualMinutes: Int? {
        guard let endedAt else { return nil }
        return max(0, Int(endedAt.timeIntervalSince(startedAt) / 60))
    }
}
