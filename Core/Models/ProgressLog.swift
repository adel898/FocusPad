// Core/Models/ProgressLog.swift
import Foundation
import SwiftData

/// يسجل تغيّر التغطية والثقة بعد جلسة دراسة/مراجعة.
/// مثال: +0.25 تغطية، +0.10 ثقة، مع تلميح عن الموضوع والملاحظة الأصلية.
@Model
final class ProgressLog {
    // تلميحات نصية بدلاً من علاقات الآن
    var courseCode: String?
    var topicTitleHint: String?
    var noteRefHint: String?    // يمكن لاحقًا ربطه بـ NotePage

    // تغيّرات نسبية (قد تكون سالبة/موجبة)
    // مثال: 0.25 = +25%
    var deltaCoverage: Double
    // مثال: 0.10 = +10% ثقة
    var deltaConfidence: Double

    // علامات إضافية سريعة
    var hardestPartStillRemaining: Bool

    // وقت التسجيل
    var loggedAt: Date

    // ملاحظات قصيرة اختيارية
    var notes: String?

    // طوابع
    var createdAt: Date
    var updatedAt: Date

    init(
        courseCode: String? = nil,
        topicTitleHint: String? = nil,
        noteRefHint: String? = nil,
        deltaCoverage: Double,
        deltaConfidence: Double,
        hardestPartStillRemaining: Bool = false,
        loggedAt: Date = .now,
        notes: String? = nil
    ) {
        self.courseCode = courseCode
        self.topicTitleHint = topicTitleHint
        self.noteRefHint = noteRefHint
        self.deltaCoverage = deltaCoverage
        self.deltaConfidence = deltaConfidence
        self.hardestPartStillRemaining = hardestPartStillRemaining
        self.loggedAt = loggedAt
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }
}
