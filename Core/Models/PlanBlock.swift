import Foundation
import SwiftData

@Model
final class PlanBlock {
    // MARK: Identity
    @Attribute(.unique) var id: UUID

    // MARK: Core
    var taskTitle: String

    /// نخزّن النوع كـ String اختياري لضمان مرونة المخطط
    /// ونوفّر جسرًا مريحًا عبر PlanBlock+KindBridge.swift
    var kindRaw: String? = nil

    var start: Date
    var end: Date

    /// الحالة الخام: planned / inprogress / done / deferred ...
    var statusRaw: String

    /// سبب التأجيل (خام)
    var deferReasonRaw: String?

    /// دقائق مُنجَزة فعليًا (إن وُجدت)
    var actualMinutes: Int?

    /// تقييم التركيز 0..1 (إن وُجد)
    var focusScore: Double?

    /// عدد المقاطعات أثناء الجلسة
    var interruptions: Int

    /// ملاحظات حرّة
    var notes: String?

    // MARK: - Designated initializer (لا يتطلب kindRaw)
    init(
        id: UUID = UUID(),
        taskTitle: String,
        start: Date,
        end: Date,
        statusRaw: String,
        deferReasonRaw: String? = nil,
        actualMinutes: Int? = nil,
        focusScore: Double? = nil,
        interruptions: Int = 0,
        notes: String? = nil,
        kindRaw: String? = nil
    ) {
        self.id = id
        self.taskTitle = taskTitle
        self.start = start
        self.end = end
        self.statusRaw = statusRaw
        self.deferReasonRaw = deferReasonRaw
        self.actualMinutes = actualMinutes
        self.focusScore = focusScore
        self.interruptions = interruptions
        self.notes = notes
        self.kindRaw = kindRaw
    }
}
