// Core/Models/Assessment.swift
import Foundation
import SwiftData

@Model
final class Assessment {
    // عنوان واضح: "Midterm", "Quiz 2", "Project Milestone A"
    var title: String

    // نوع التقييم
    // mid | final | quiz | assignment | project | discussion | other
    var typeRaw: String

    // نافذة الاستحقاق (يمكن أن تكون نفس اليوم)
    var dueStart: Date
    var dueEnd: Date

    // وزن اختياري (0..1) إن رغبت بإدخاله
    var weight: Double?

    // الموداليتي المهيمنة (تحليل المحرك)
    // theory | problems | lab | drafting | programming | readingWriting
    var modalityRaw: String

    // جهد متوقع بالدقائق (اختياري)
    var expectedEffortMinutes: Int?

    // موعد صارم؟ (يمنع الانزلاق التلقائي)
    var strictDeadline: Bool

    // ملاحظات قصيرة اختيارية
    var notes: String?

    // طوابع
    var createdAt: Date
    var updatedAt: Date

    init(
        title: String,
        typeRaw: String = "other",
        dueStart: Date,
        dueEnd: Date,
        weight: Double? = nil,
        modalityRaw: String = "theory",
        expectedEffortMinutes: Int? = nil,
        strictDeadline: Bool = true,
        notes: String? = nil
    ) {
        self.title = title
        self.typeRaw = typeRaw
        self.dueStart = dueStart
        self.dueEnd = dueEnd
        self.weight = weight
        self.modalityRaw = modalityRaw
        self.expectedEffortMinutes = expectedEffortMinutes
        self.strictDeadline = strictDeadline
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    // واجهات مريحة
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
    var modality: Modality {
        get { Modality(rawValue: modalityRaw) ?? .theory }
        set { modalityRaw = newValue.rawValue }
    }
}
