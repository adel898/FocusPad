// Core/Models/ICSImport.swift
import Foundation
import SwiftData

/// سجلّ عملية استيراد لملف ICS: الإصدار، العدّ، الأخطاء.
@Model
final class ICSImport {
    // تلميح لربط المصدر لاحقًا (بدون علاقة الآن)
    var sourceLabelHint: String?   // مثال: "NU-Fall-2025-ICS"

    // تعريف هذه العملية
    var version: Int               // رقم إصدار داخلي يزيد مع كل إعادة استيراد
    var parsedCount: Int           // عدد الأحداث/التكرارات المستخرجة
    var errorsJSON: String?        // JSON نصي لأخطاء/تحذيرات (اختياري)

    // ملخّص سريع
    var addedCount: Int
    var changedCount: Int
    var removedCount: Int

    // طوابع زمنية
    var importedAt: Date
    var createdAt: Date
    var updatedAt: Date

    init(
        sourceLabelHint: String? = nil,
        version: Int,
        parsedCount: Int,
        errorsJSON: String? = nil,
        addedCount: Int = 0,
        changedCount: Int = 0,
        removedCount: Int = 0,
        importedAt: Date = .now
    ) {
        self.sourceLabelHint = sourceLabelHint
        self.version = max(1, version)
        self.parsedCount = max(0, parsedCount)
        self.errorsJSON = errorsJSON
        self.addedCount = max(0, addedCount)
        self.changedCount = max(0, changedCount)
        self.removedCount = max(0, removedCount)
        self.importedAt = importedAt
        self.createdAt = .now
        self.updatedAt = .now
    }
}
