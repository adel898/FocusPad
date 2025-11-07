import Foundation

// جسر يوفّر وصولًا مريحًا لنوع الدراسة كـ StudyKind
extension PlanBlock {
    var kind: StudyKind? {
        get {
            guard let raw = kindRaw else { return nil }
            return StudyKind(rawValue: raw)
        }
        set {
            kindRaw = newValue?.rawValue
        }
    }

    /// مُنشئ مريح يقبل StudyKind (اختياريًا) ويحوّله إلى kindRaw
    convenience init(
        taskTitle: String,
        kind: StudyKind?,
        start: Date,
        end: Date,
        statusRaw: String,
        deferReasonRaw: String? = nil,
        actualMinutes: Int? = nil,
        focusScore: Double? = nil,
        interruptions: Int = 0,
        notes: String? = nil
    ) {
        self.init(
            taskTitle: taskTitle,
            start: start,
            end: end,
            statusRaw: statusRaw,
            deferReasonRaw: deferReasonRaw,
            actualMinutes: actualMinutes,
            focusScore: focusScore,
            interruptions: interruptions,
            notes: notes,
            kindRaw: kind?.rawValue
        )
    }
}
