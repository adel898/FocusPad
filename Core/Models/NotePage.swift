// Core/Models/NotePage.swift
import Foundation
import SwiftData

/// صفحة ملاحظات مرتبطة ذهنيًا بمقرر/توبيك/تقييم (تلميحات نصية مؤقتًا)
@Model
final class NotePage {
    // تلميحات بدل العلاقات الآن
    var courseCode: String?
    var topicHint: String?
    var assessmentHint: String?

    // محتوى المذكرة
    var title: String
    var richText: String?          // نص منسق/مبسّط (يمكن أن نخزن Markdown لاحقًا)
    var pencilData: Data?          // بيانات PencilKit (سنملأها لاحقًا عندما ندمج PKDrawing)

    // مهام مستخرجة تلقائيًا (مؤقتًا كنصوص)
    var extractedActions: [String]

    // طوابع زمنية
    var createdAt: Date
    var updatedAt: Date

    init(
        courseCode: String? = nil,
        topicHint: String? = nil,
        assessmentHint: String? = nil,
        title: String,
        richText: String? = nil,
        pencilData: Data? = nil,
        extractedActions: [String] = []
    ) {
        self.courseCode = courseCode
        self.topicHint = topicHint
        self.assessmentHint = assessmentHint
        self.title = title
        self.richText = richText
        self.pencilData = pencilData
        self.extractedActions = extractedActions
        self.createdAt = .now
        self.updatedAt = .now
    }
}
