// Core/Models/EventOccurrence.swift
import Foundation
import SwiftData

/// نسخة موسّعة فعلية من الحدث المتكرر (Occurrence) بعد تطبيق RRULE/EXDATE/RECURRENCE-ID.
@Model
final class EventOccurrence {
    // تلميحات ربط بدلاً من علاقات الآن
    var templateUID: String?   // يطابق EventTemplate.uid عند توفره
    var uid: String?           // عادة نفس UID من ICS (قد يبقى اختياري)
    var recurrenceId: String?  // RECURRENCE-ID كنص (لو وُجد)

    // بيانات العرض
    var title: String
    // lecture | tutorial | lab | other
    var sessionTypeRaw: String
    var location: String?
    var tzID: String?

    // التوقيت الفعلي
    var start: Date
    var end: Date

    // حالة الاستثناء لهذه النسخة
    // normal | cancelled | moved
    var exceptionTypeRaw: String

    // ملاحظات
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        templateUID: String? = nil,
        uid: String? = nil,
        recurrenceId: String? = nil,
        title: String,
        sessionTypeRaw: String = "lecture",
        location: String? = nil,
        tzID: String? = nil,
        start: Date,
        end: Date,
        exceptionTypeRaw: String = "normal",
        notes: String? = nil
    ) {
        self.templateUID = templateUID
        self.uid = uid
        self.recurrenceId = recurrenceId
        self.title = title
        self.sessionTypeRaw = sessionTypeRaw
        self.location = location
        self.tzID = tzID
        self.start = start
        self.end = end
        self.exceptionTypeRaw = exceptionTypeRaw
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum SessionType: String, CaseIterable { case lecture, tutorial, lab, other }
    var sessionType: SessionType {
        get { SessionType(rawValue: sessionTypeRaw) ?? .lecture }
        set { sessionTypeRaw = newValue.rawValue }
    }

    enum ExceptionType: String, CaseIterable { case normal, cancelled, moved }
    var exceptionType: ExceptionType {
        get { ExceptionType(rawValue: exceptionTypeRaw) ?? .normal }
        set { exceptionTypeRaw = newValue.rawValue }
    }

    var durationMinutes: Int {
        max(0, Int(end.timeIntervalSince(start) / 60))
    }
}
