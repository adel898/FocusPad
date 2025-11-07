import Foundation
import SwiftData
import Combine

@MainActor
final class RuntimeSessionManager: ObservableObject {
    static let shared = RuntimeSessionManager()
    private init() {}

    // MARK: - Session State
    @Published var isRunning: Bool = false
    @Published var remainingSeconds: Int = 0
    @Published var title: String = ""

    @Published var courseCode: String?
    @Published var topic: String?
    @Published var kind: StudyKind?

    private var endAt: Date?
    private var timer: Timer?
    private weak var context: ModelContext?

    // MARK: - Controls
    func start(
        context: ModelContext,
        courseCode: String?,
        topic: String?,
        kind: StudyKind,
        title: String,
        minutes: Int
    ) {
        self.context = context
        self.courseCode = courseCode
        self.topic = topic
        self.kind = kind
        self.title = title

        self.endAt = Date().addingTimeInterval(TimeInterval(minutes * 60))
        self.isRunning = true
        tickAndScheduleTimer()
    }

    func extend(minutes: Int) {
        guard isRunning, let end = endAt else { return }
        endAt = end.addingTimeInterval(TimeInterval(minutes * 60))
        tickAndScheduleTimer()
    }

    func snooze(minutes: Int) {
        guard isRunning else { return }
        endAt = Date().addingTimeInterval(TimeInterval(minutes * 60))
        tickAndScheduleTimer()
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        remainingSeconds = 0
        title = ""
        endAt = nil
        FPNotificationCenter.shared.cancelFocusSessionNotifications()
    }

    func stopAndAutoLog(note: String? = nil) {
        var spentMinutes: Int?
        if let end = endAt {
            let total = max(0, Int(-end.timeIntervalSinceNow))
            spentMinutes = max(1, total / 60)
        }

        if let ctx = context {
            let log = ProgressLog(
                courseCode: courseCode,
                topicTitleHint: topic ?? title,
                noteRefHint: kind?.shortTag,
                deltaCoverage: 0,
                deltaConfidence: 0,
                hardestPartStillRemaining: false,
                loggedAt: .now,
                notes: note
            )
            ctx.insert(log)
            try? ctx.save()
        }

        ProfileTracker.shared.updateAfterLog(
            courseCode: courseCode,
            deltaCoverage: 0,
            deltaConfidence: 0,
            minutes: spentMinutes
        )

        cancel()
        NotificationCenter.default.post(name: .fpLogNowRequested, object: nil)
    }

    // MARK: - Timer (Swift 6 safe)
    private func tickAndScheduleTimer() {
        timer?.invalidate()
        guard let end = endAt else { return }

        remainingSeconds = max(0, Int(end.timeIntervalSinceNow))

        FPNotificationCenter.shared.cancelFocusSessionNotifications()
        FPNotificationCenter.shared.scheduleEndOfSliceAfter(
            seconds: max(60, remainingSeconds),
            taskTitle: title
        )

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            // لا نلمس self خارج الـTask لتجنب تحذير Swift 6
            Task { @MainActor [weak self] in
                guard let self = self, let end = self.endAt else { return }
                let left = Int(end.timeIntervalSinceNow)
                self.remainingSeconds = max(0, left)

                if self.remainingSeconds <= 0 {
                    self.timer?.invalidate()
                    self.timer = nil
                    self.isRunning = false
                    self.stopAndAutoLog()
                }
            }
        }
        if let t = timer { RunLoop.main.add(t, forMode: .common) }
    }
}
