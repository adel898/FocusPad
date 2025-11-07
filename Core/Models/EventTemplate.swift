// Core/Models/EventTemplate.swift
import Foundation
import SwiftData

/// تعريف حدث متكرر قادم من ICS (السلسلة الأساسية قبل التوسيع).
@Model
final class EventTemplate {
    // معرف سلسلة الحدث من ملف ICS (UID)
    var uid: String

    // بيانات وصفية أساسية
    var title: String
    // lecture | tutorial | lab | other
    var sessionTypeRaw: String
    var location: String?
    var tzID: String?          // Timezone identifier (مثلاً "Africa/Cairo")

    // قواعد التكرار والاستثناءات بصيغة JSON نصّي مبسط (سيملؤها المحلل لاحقاً)
    var rruleJSON: String?     // تمثيل RRULE
    var exdatesJSON: String?   // قائمة EXDATEs

    // مدة افتراضية (بالدقائق) عند الحاجة
    var defaultDurationMinutes: Int

    // ملاحظات اختيارية
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        uid: String,
        title: String,
        sessionTypeRaw: String = "lecture",
        location: String? = nil,
        tzID: String? = nil,
        rruleJSON: String? = nil,
        exdatesJSON: String? = nil,
        defaultDurationMinutes: Int = 60,
        notes: String? = nil
    ) {
        self.uid = uid
        self.title = title
        self.sessionTypeRaw = sessionTypeRaw
        self.location = location
        self.tzID = tzID
        self.rruleJSON = rruleJSON
        self.exdatesJSON = exdatesJSON
        self.defaultDurationMinutes = max(1, defaultDurationMinutes)
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum SessionType: String, CaseIterable { case lecture, tutorial, lab, other }
    var sessionType: SessionType {
        get { SessionType(rawValue: sessionTypeRaw) ?? .lecture }
        set { sessionTypeRaw = newValue.rawValue }
    }
}
