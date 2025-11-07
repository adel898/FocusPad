// Core/Models/PerformanceProfile.swift
import Foundation
import SwiftData

/// ملف أداء تراكمي لكل (مادة × موداليتي).
/// يُحدَّث من نتائج الجلسات والدرجات بشكل تزايدي.
@Model
final class PerformanceProfile {
    // مفاتيح تعريف (بدل العلاقات الآن)
    var courseCode: String             // مثال: "CVL281"
    // theory | problems | lab | drafting | programming | readingWriting
    var modalityRaw: String

    // مؤشرات أساسية (0..1) حيثما أمكن
    var masteryScore: Double           // تقدير الإتقان الحالي (0 ضعيف .. 1 ممتاز)
    var avoidanceIndex: Double         // نزعة التهرّب (0 لا يوجد .. 1 عالي)
    var timePerPercentEMA: Double      // متوسط زمني (دقائق لكل 1% تقدم)، أُسّي

    // اتجاه & تذبذب الدرجات/الأداء
    // trend: up | flat | down
    var trendRaw: String
    // volatility: low | med | high
    var volatilityRaw: String

    // أيام الإهمال (تُحدّث يومياً)
    var neglectDays: Int

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        courseCode: String,
        modalityRaw: String = "theory",
        masteryScore: Double = 0.0,
        avoidanceIndex: Double = 0.0,
        timePerPercentEMA: Double = 60.0,
        trendRaw: String = "flat",
        volatilityRaw: String = "med",
        neglectDays: Int = 0
    ) {
        self.courseCode = courseCode
        self.modalityRaw = modalityRaw
        self.masteryScore = PerformanceProfile.clamp01(masteryScore)
        self.avoidanceIndex = PerformanceProfile.clamp01(avoidanceIndex)
        self.timePerPercentEMA = max(1.0, timePerPercentEMA)
        self.trendRaw = trendRaw
        self.volatilityRaw = volatilityRaw
        self.neglectDays = max(0, neglectDays)
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum Modality: String, CaseIterable {
        case theory, problems, lab, drafting, programming, readingWriting
    }
    var modality: Modality {
        get { Modality(rawValue: modalityRaw) ?? .theory }
        set { modalityRaw = newValue.rawValue }
    }

    enum Trend: String, CaseIterable {
        case up, flat, down
    }
    var trend: Trend {
        get { Trend(rawValue: trendRaw) ?? .flat }
        set { trendRaw = newValue.rawValue }
    }

    enum Volatility: String, CaseIterable {
        case low, med, high
    }
    var volatility: Volatility {
        get { Volatility(rawValue: volatilityRaw) ?? .med }
        set { volatilityRaw = newValue.rawValue }
    }

    // تحديث أسي بسيط للمتوسط الزمني (دقيقة لكل 1% تقدم)
    func updateTimePerPercentEMA(newSample minutesPerPercent: Double, alpha: Double = 0.2) {
        let mpp = max(1.0, minutesPerPercent)
        timePerPercentEMA = (1 - alpha) * timePerPercentEMA + alpha * mpp
        updatedAt = .now
    }

    func updateMastery(_ value: Double) {
        masteryScore = PerformanceProfile.clamp01(value)
        updatedAt = .now
    }

    func updateAvoidance(_ value: Double) {
        avoidanceIndex = PerformanceProfile.clamp01(value)
        updatedAt = .now
    }

    private static func clamp01(_ x: Double) -> Double {
        max(0, min(1, x))
    }
}
