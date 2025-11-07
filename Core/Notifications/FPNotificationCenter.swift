// Core/Notifications/FPNotificationCenter.swift
import Foundation
import UserNotifications

@MainActor
final class FPNotificationCenter {
    static let shared = FPNotificationCenter()
    private init() {}

    /// طلب الإذن + تسجيل فئات الأزرار + تعيين الـ delegate
    func setup() async {
        let center = UNUserNotificationCenter.current()
        center.setNotificationCategories([focusSessionCategory()])
        center.delegate = FPNotificationDelegate.shared

        do {
            _ = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            print("Notifications authorization failed: \(error)")
        }
    }

    /// جدولة تنبيه نهاية الشريحة (بالدقائق)
    func scheduleEndOfSliceNotification(after minutes: Int, taskTitle: String) {
        let seconds = max(60, minutes * 60)
        scheduleEndOfSliceAfter(seconds: seconds, taskTitle: taskTitle)
    }

    /// جدولة تنبيه نهاية الشريحة (بالثواني) — للاستخدام مع العدّاد الحيّ
    func scheduleEndOfSliceAfter(seconds: Int, taskTitle: String) {
        let content = UNMutableNotificationContent()
        content.title = "Time’s up: \(taskTitle)"
        content.body  = "Extend 10m, Snooze 2m, or Log now."
        content.sound = .default
        content.categoryIdentifier = "FP_FOCUS_SESSION"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: "FP_END_OF_SLICE", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    /// إلغاء أي تنبيهات جلسة نشطة
    func cancelFocusSessionNotifications() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["FP_END_OF_SLICE"])
    }

    // MARK: - Categories & Actions
    private func focusSessionCategory() -> UNNotificationCategory {
        let extend = UNNotificationAction(
            identifier: "FP_EXTEND_10",
            title: "Extend 10m",
            options: []
        )
        let snooze = UNNotificationAction(
            identifier: "FP_SNOOZE_2",
            title: "Snooze 2m",
            options: []
        )
        let log = UNTextInputNotificationAction(
            identifier: "FP_LOG_NOW",
            title: "Log now",
            options: [],
            textInputButtonTitle: "Save",
            textInputPlaceholder: "Coverage %, confidence %, notes"
        )
        return UNNotificationCategory(
            identifier: "FP_FOCUS_SESSION",
            actions: [extend, snooze, log],
            intentIdentifiers: [],
            options: []
        )
    }
}
