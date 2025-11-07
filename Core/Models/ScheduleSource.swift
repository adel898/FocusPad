// Core/Models/ScheduleSource.swift
import Foundation
import SwiftData

/// يمثل مصدر الجدول للفصل الدراسي (ICS-first).
@Model
final class ScheduleSource {
    // kind: نبدأ بـ "ics" لدعمك الحالي، ونتركها نصًا لتوافق التخزين
    var kindRaw: String          // "ics"
    var label: String            // اسم وصفي: "NU-Fall-2025-ICS"
    var fileHash: String?        // بصمة للمقارنة عند إعادة الاستيراد (اختياري)
    var descriptionText: String? // ملاحظة اختيارية

    // تتبّع الاستيراد
    var importCount: Int
    var lastImportedAt: Date?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        kindRaw: String = "ics",
        label: String,
        fileHash: String? = nil,
        descriptionText: String? = nil,
        importCount: Int = 0,
        lastImportedAt: Date? = nil
    ) {
        self.kindRaw = kindRaw
        self.label = label
        self.fileHash = fileHash
        self.descriptionText = descriptionText
        self.importCount = max(0, importCount)
        self.lastImportedAt = lastImportedAt
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum Kind: String, CaseIterable { case ics }
    var kind: Kind {
        get { Kind(rawValue: kindRaw) ?? .ics }
        set { kindRaw = newValue.rawValue }
    }
}
