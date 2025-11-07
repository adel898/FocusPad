// Core/Persistence/ModelContainerProvider.swift
import Foundation
import SwiftData

/// موحّد تهيئة SwiftData Schema والحاوية.
/// مفيد للفحوص، البذور، أو إنشاء حاويات بديلة للاختبارات.
@MainActor
enum ModelContainerProvider {

    /// جميع الموديلات المستخدمة في FocusPad (تحديث هذا المكان فقط عند إضافة موديل جديد).
    static var allModels: [any PersistentModel.Type] {
        [
            Term.self,
            Course.self,
            Topic.self,
            Assessment.self,
            ManualEvent.self,
            StudyTask.self,
            PlanBlock.self,
            PomodoroSession.self,
            ProgressLog.self,
            NotePage.self,
            GradeItem.self,
            GradeRecord.self,
            PerformanceProfile.self,
            ScheduleSource.self,
            ICSImport.self,
            EventTemplate.self,
            EventOccurrence.self,
            DayCheckIn.self,
            AnalyticsSnapshot.self
        ]
    }

    /// ينشئ ModelContainer افتراضي للتطبيق.
    static func make() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        let schema = Schema(allModels)
        return try ModelContainer(for: schema, configurations: config)
    }

    /// حاوية ذاكرية للاختبارات/المعاينات.
    static func makeInMemory() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let schema = Schema(allModels)
        return try ModelContainer(for: schema, configurations: config)
    }
}
