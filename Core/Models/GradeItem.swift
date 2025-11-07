// Core/Models/GradeItem.swift
import Foundation
import SwiftData

/// عنصر تقييم يمكن ربط درجات متعددة به لاحقًا (محاولة/أجزاء) — سنضيف GradeRecord لاحقًا.
@Model
final class GradeItem {
    // تعيين ذهني بدلاً من علاقات الآن
    var courseCode: String?         // مثال: "CVL281"

    // تعريف أساسي
    var title: String               // "Quiz 2", "Midterm", "Final", "Assignment 1" ...
    // النوع كنص لتوافق SwiftData: mid | final | quiz | assignment | project | labReport | other
    var typeRaw: String

    // التاريخ/الزمن الأساسي (يمكن أن يكون تاريخ الحدث أو تاريخ التصحيح)
    var date: Date

    // وزن اختياري (0..1). إن لم يُعرف بعد، اتركه nil
    var weight: Double?

    // مقياس الدرجات (نسمح بالنِّسَب أو بالنِّقاط)
    // إن استخدمت نسب لاحقًا في GradeRecord، يبقى هذا اختياريًا هنا.
    var maxPoints: Double?

    // ملاحظات
    var notes: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        courseCode: String? = nil,
        title: String,
        typeRaw: String = "other",
        date: Date,
        weight: Double? = nil,
        maxPoints: Double? = nil,
        notes: String? = nil
    ) {
        self.courseCode = courseCode
        self.title = title
        self.typeRaw = typeRaw
        self.date = date
        self.weight = weight
        self.maxPoints = maxPoints
        self.notes = notes
        self.createdAt = .now
        self.updatedAt = .now
    }

    enum Kind: String, CaseIterable {
        case mid, final, quiz, assignment, project, labReport, other
    }
    var kind: Kind {
        get { Kind(rawValue: typeRaw) ?? .other }
        set { typeRaw = newValue.rawValue }
    }
}
