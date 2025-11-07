// Core/Models/GradeRecord.swift
import Foundation
import SwiftData

/// يسجل درجة عنصر تقييم معيّن (Quiz/Mid/Final/Assignment...) كنسبة أو كنقاط.
/// نتجنب العلاقات الآن، ونحفظ تلميحات نصية لتفادي كسر البناء.
@Model
final class GradeRecord {
    // تلميحات ربط بدل العلاقات (سنربط لاحقاً عند استقرار البنية)
    var courseCode: String?      // مثال: "CVL281"
    var gradeItemTitleHint: String? // مثال: "Quiz 2"

    // تمثيل الدرجة: إمّا نسبة مئوية أو نقاط
    // إن زودت percent، يُستخدم مباشرة. وإلا يُحسب من النقاط إن وُجدت.
    var percent: Double?         // 0..100
    var pointsEarned: Double?    // نقاط محصّلة
    var pointsMax: Double?       // الحد الأقصى للنقاط (للحساب)

    // تاريخ الإدخال/التصحيح
    var recordedAt: Date

    // ملاحظات قصيرة
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        courseCode: String? = nil,
        gradeItemTitleHint: String? = nil,
        percent: Double? = nil,
        pointsEarned: Double? = nil,
        pointsMax: Double? = nil,
        recordedAt: Date = .now,
        notes: String? = nil
    ) {
        self.courseCode = courseCode
        self.gradeItemTitleHint = gradeItemTitleHint
        self.percent = percent
        self.pointsEarned = pointsEarned
        self.pointsMax = pointsMax
        self.recordedAt = recordedAt
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    /// نسبة مئوية محسوبة بأمان:
    /// - إن وُجد percent تُعاد كما هي (مقصوصة بين 0..100).
    /// - وإلا إن وُجد pointsEarned و pointsMax صحيحتان تُحسب = (earned/max)*100.
    var computedPercent: Double? {
        if let p = percent {
            return GradeRecord.clamp(p, min: 0, max: 100)
        }
        if let earned = pointsEarned, let max = pointsMax, max > 0 {
            return GradeRecord.clamp((earned / max) * 100.0, min: 0, max: 100)
        }
        return nil
    }

    /// تعيد قيمة بين 0 و 1 (لتغذية التحليلات بسهولة)
    var normalizedScore: Double? {
        guard let cp = computedPercent else { return nil }
        return GradeRecord.clamp(cp / 100.0, min: 0, max: 1)
    }

    private static func clamp(_ x: Double, min lo: Double, max hi: Double) -> Double {
        return Swift.max(lo, Swift.min(hi, x))
    }
}
