import SwiftUI
import SwiftData   // ← مهم

@main
struct FocusPadApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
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
        ]) // ← تربط SwiftData بالتطبيق
    }
}
