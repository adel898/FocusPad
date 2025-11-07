// Core/Models/Topic.swift
import Foundation
import SwiftData

@Model
final class Topic {
    // عنوان واضح مثل: "Lecture 5 — Shear & Bending" أو "Tutorial 3"
    var title: String

    // ترتيب داخل المقرر (اختياري لعرض منظم)
    var ordinal: Int

    // نوع التعلّم (نخزنه كسلسلة لضمان توافق SwiftData)
    // theory | problems | lab | drafting | programming | readingWriting
    var modalityRaw: String

    // من جدول الفصل عبر ICS أو تقدير يدوي
    var plannedDate: Date?

    // تقدمك على هذا التوبيك
    // 0...1 (مثلاً 0.4 = 40%)
    var coverage: Double
    // 0...1 (ثقتك الحالية)
    var confidence: Double
    // هل الجزء الأصعب ما زال متبقياً؟ (مثلاً المسائل)
    var hardestPartRemaining: Bool

    // تقدير الوقت المتبقي بالدقائق + هامش عدم يقين تقريبي
    var estimatedRemainingMinutes: Int
    var remainingCI_low: Int
    var remainingCI_high: Int

    // آخر مرة لمست فيها هذا التوبيك (لـ Neglect)
    var lastTouchedAt: Date?

    // طوابع
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String,
        ordinal: Int = 0,
        modalityRaw: String = "theory",
        plannedDate: Date? = nil,
        coverage: Double = 0,
        confidence: Double = 0,
        hardestPartRemaining: Bool = false,
        estimatedRemainingMinutes: Int = 60,
        remainingCI_low: Int = 45,
        remainingCI_high: Int = 90,
        lastTouchedAt: Date? = nil
    ) {
        self.title = title
        self.ordinal = ordinal
        self.modalityRaw = modalityRaw
        self.plannedDate = plannedDate
        self.coverage = coverage
        self.confidence = confidence
        self.hardestPartRemaining = hardestPartRemaining
        self.estimatedRemainingMinutes = estimatedRemainingMinutes
        self.remainingCI_low = remainingCI_low
        self.remainingCI_high = remainingCI_high
        self.lastTouchedAt = lastTouchedAt
        self.createdAt = .now
        self.updatedAt = .now
    }

    // واجهة مريحة للتعامل مع الـ modality كـ enum
    enum Modality: String, CaseIterable {
        case theory, problems, lab, drafting, programming, readingWriting
    }
    var modality: Modality {
        get { Modality(rawValue: modalityRaw) ?? .theory }
        set { modalityRaw = newValue.rawValue }
    }
}
