// Core/Models/AnalyticsSnapshot.swift
import Foundation
import SwiftData

/// لقطة مجمعة للإنسايتس تُحدَّث دورياً لتسريع العرض وتقليل الحسابات الفورية.
@Model
final class AnalyticsSnapshot {
    // نطاق زمني مغطّى بهذه اللقطة (اختياري)
    var rangeStart: Date?
    var rangeEnd: Date?

    // تمثيلات JSON خفيفة (نصية لتفادي مشكلات التوافق)
    // أمثلة: {"0":0.1,"1":0.05,...,"23":0.08} أو أية بنية مناسبة
    var peakHoursJSON: String?           // توزيع الأداء على ساعات اليوم
    var avoidanceByCourseJSON: String?   // مؤشر التهرّب لكل مقرر
    var riskHeatmapJSON: String?         // Course × Modality مخاطر
    var timePerPercentJSON: String?      // دقائق لكل 1% تقدم لكل مقرر/موداليتي
    var carryOverFlagsJSON: String?      // توصيات مستمرة للفصل القادم

    // رقم نسخة للمخطط (للتطور المستقبلي)
    var schemaVersion: Int

    // طوابع زمنية
    var computedAt: Date
    var createdAt: Date
    var updatedAt: Date

    init(
        rangeStart: Date? = nil,
        rangeEnd: Date? = nil,
        peakHoursJSON: String? = nil,
        avoidanceByCourseJSON: String? = nil,
        riskHeatmapJSON: String? = nil,
        timePerPercentJSON: String? = nil,
        carryOverFlagsJSON: String? = nil,
        schemaVersion: Int = 1,
        computedAt: Date = .now
    ) {
        self.rangeStart = rangeStart
        self.rangeEnd = rangeEnd
        self.peakHoursJSON = peakHoursJSON
        self.avoidanceByCourseJSON = avoidanceByCourseJSON
        self.riskHeatmapJSON = riskHeatmapJSON
        self.timePerPercentJSON = timePerPercentJSON
        self.carryOverFlagsJSON = carryOverFlagsJSON
        self.schemaVersion = max(1, schemaVersion)
        self.computedAt = computedAt
        self.createdAt = .now
        self.updatedAt = .now
    }
}
