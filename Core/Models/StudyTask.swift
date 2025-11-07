// Core/Models/StudyTask.swift
import Foundation
import SwiftData

/// مهمة قابلة للجدولة (Slice) ينشئها المخطط اليومي/الأسبوعي.
/// لاحقًا سنربطها بـ Course/Topic/Assessment كعلاقات اختيارية، لكن الآن نحفظ إشارات نصية فقط لتفادي كسر البناء.
@Model
final class StudyTask {
    // عنوان موجز للمهمة يظهر في الجدول الزمني
    var title: String

    // مرجع نصي اختياري (بدلاً من علاقة حالية)
    var courseCode: String?
    var topicHint: String?
    var assessmentHint: String?

    // نوع المهمة (يُخزّن كنص لأمان SwiftData)
    // read | problems | review | summary | project
    var kindRaw: String

    // زمن الهدف بالدقائق، وحدود تقطيع الشريحة
    var targetMinutes: Int
    var minSliceMinutes: Int
    var maxSliceMinutes: Int

    // لقطة أولوية مجمّعة (JSON بسيط لاحقًا) — اختيارية
    var prioritySnapshotJSON: String?

    // ملاحظات قصيرة
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String,
        courseCode: String? = nil,
        topicHint: String? = nil,
        assessmentHint: String? = nil,
        kindRaw: String = "read",
        targetMinutes: Int = 30,
        minSliceMinutes: Int = 15,
        maxSliceMinutes: Int = 45,
        prioritySnapshotJSON: String? = nil,
        notes: String? = nil
    ) {
        self.title = title
        self.courseCode = courseCode
        self.topicHint = topicHint
        self.assessmentHint = assessmentHint
        self.kindRaw = kindRaw
        self.targetMinutes = targetMinutes
        self.minSliceMinutes = minSliceMinutes
        self.maxSliceMinutes = maxSliceMinutes
        self.prioritySnapshotJSON = prioritySnapshotJSON
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum Kind: String, CaseIterable {
        case read, problems, review, summary, project
    }
    var kind: Kind {
        get { Kind(rawValue: kindRaw) ?? .read }
        set { kindRaw = newValue.rawValue }
    }
}
