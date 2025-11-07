// Core/Models/Course.swift
import Foundation
import SwiftData

@Model
final class Course {
    // مثال للتمييز: "CVL281" أو "CSC111"
    @Attribute(.unique) var code: String
    var title: String

    // عدد الساعات (للاستخدام في الأوزان/الأولوية)
    var creditHours: Int

    // نوع المقرر (نخزّنه كسلسلة آمنة لتجنّب مشاكل enum مع التخزين)
    // القيم المقترحة: "math", "drafting", "programming", "reading", "mixed"
    var courseKindRaw: String

    // لون اختياري لتمييز المقرر في المخطط الزمني (hex مثل "#17B3A3")
    var colorHex: String?

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        code: String,
        title: String,
        creditHours: Int,
        courseKindRaw: String = "mixed",
        colorHex: String? = nil
    ) {
        self.code = code
        self.title = title
        self.creditHours = creditHours
        self.courseKindRaw = courseKindRaw
        self.colorHex = colorHex
        self.createdAt = .now
        self.updatedAt = .now
    }

    // واجهة مريحة للتعامل مع النوع كـ enum في الكود دون تخزينه مباشرة
    enum CourseKind: String, CaseIterable {
        case math, drafting, programming, reading, mixed
    }
    var courseKind: CourseKind {
        get { CourseKind(rawValue: courseKindRaw) ?? .mixed }
        set { courseKindRaw = newValue.rawValue }
    }
}
