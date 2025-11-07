// Core/Models/DayCheckIn.swift
import Foundation
import SwiftData

/// فحص صباح اليوم: يحدد الميزانية الذهنية وسعات المذاكرة المقترحة.
@Model
final class DayCheckIn {
    // تاريخ اليوم (احفظه كما هو؛ يمكن لاحقاً توحيده لبداية اليوم)
    var date: Date

    // إدخالات المستخدم
    var sleepHours: Double?      // 0..24
    var focusLevel: Double?      // 0..1
    var energyLevel: Double?     // 0..1

    // توصيف الميزانية: busy | calm (نص لتوافق التخزين)
    var budgetRaw: String        // "busy" أو "calm"

    // سعات المذاكرة المقترحة لهذا اليوم بالدقائق (مثلاً 120..180 أو 240..300)
    var minStudyMinutes: Int
    var maxStudyMinutes: Int

    // ملاحظات قصيرة (اختياري)
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        date: Date = .now,
        sleepHours: Double? = nil,
        focusLevel: Double? = nil,
        energyLevel: Double? = nil,
        budgetRaw: String = "busy",
        minStudyMinutes: Int = 120,
        maxStudyMinutes: Int = 180,
        notes: String? = nil
    ) {
        self.date = date
        self.sleepHours = sleepHours
        self.focusLevel = focusLevel
        self.energyLevel = energyLevel
        self.budgetRaw = budgetRaw
        // Clamp mins/max without touching `self` before full initialization
        let clampedMin = max(0, minStudyMinutes)
        let clampedMax = max(clampedMin, maxStudyMinutes)

        self.minStudyMinutes = clampedMin
        self.maxStudyMinutes = clampedMax
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum Budget: String, CaseIterable { case busy, calm }
    var budget: Budget {
        get { Budget(rawValue: budgetRaw) ?? .busy }
        set { budgetRaw = newValue.rawValue }
    }
}
