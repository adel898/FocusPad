// Core/Models/ManualEvent.swift
import Foundation
import SwiftData

/// حدث/نشاط تُدخله يدويًا داخل التطبيق (خارج الـ ICS),
/// مثل: نقاش مفاجئ، مراجعة جماعية، تمرين إضافي، أو حتى كويز سريع.
@Model
final class ManualEvent {
    // عنوان واضح: "Group Discussion", "Extra Problems Drill"
    var title: String

    // نوع الحدث:
    // mid | final | quiz | assignment | project | discussion | other
    var typeRaw: String

    // الموداليتي (اختياري): theory | problems | lab | drafting | programming | readingWriting
    var modalityRaw: String?

    // نافذة زمنية (قد تكون نفس اليوم/الساعة)
    var windowStart: Date
    var windowEnd: Date

    // جهد متوقع بالدقائق (اختياري)
    var expectedEffortMinutes: Int?

    // موعد صارم؟ (يمنع الانزلاق التلقائي)
    var strictDeadline: Bool

    // ملاحظات قصيرة اختيارية
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String,
        typeRaw: String = "other",
        modalityRaw: String? = nil,
        windowStart: Date,
        windowEnd: Date,
        expectedEffortMinutes: Int? = nil,
        strictDeadline: Bool = false,
        notes: String? = nil
    ) {
        self.title = title
        self.typeRaw = typeRaw
        self.modalityRaw = modalityRaw
        self.windowStart = windowStart
        self.windowEnd = windowEnd
        self.expectedEffortMinutes = expectedEffortMinutes
        self.strictDeadline = strictDeadline
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    // واجهات مريحة للاستخدام في الكود
    enum Kind: String, CaseIterable {
        case mid, final, quiz, assignment, project, discussion, other
    }
    var kind: Kind {
        get { Kind(rawValue: typeRaw) ?? .other }
        set { typeRaw = newValue.rawValue }
    }

    enum Modality: String, CaseIterable {
        case theory, problems, lab, drafting, programming, readingWriting
    }
    var modality: Modality? {
        get {
            guard let modalityRaw else { return nil }
            return Modality(rawValue: modalityRaw)
        }
        set {
            modalityRaw = newValue?.rawValue
        }
    }
}
