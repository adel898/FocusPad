// Core/Notifications/FPNotificationDelegate.swift
import Foundation
import UserNotifications

extension Notification.Name {
    /// يبث عند الضغط على "Log now" من الإشعار.
    static let fpLogNowRequested = Notification.Name("FPLogNowRequested")
}

final class FPNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = FPNotificationDelegate()
    private override init() {}

    // عرض الإشعار بينما التطبيق في الواجهة
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .list])
    }

    // التعامل مع أزرار الإجراء
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {

        switch response.actionIdentifier {
        case "FP_EXTEND_10":
            FPNotificationCenter.shared
                .scheduleEndOfSliceNotification(after: 10, taskTitle: "Focus slice (extended)")

        case "FP_SNOOZE_2":
            FPNotificationCenter.shared
                .scheduleEndOfSliceNotification(after: 2, taskTitle: "Focus slice (snoozed)")

        case "FP_LOG_NOW":
            if let textResp = response as? UNTextInputNotificationResponse {
                NotificationCenter.default.post(name: .fpLogNowRequested, object: textResp.userText)
            } else {
                NotificationCenter.default.post(name: .fpLogNowRequested, object: nil)
            }

        default:
            break
        }

        completionHandler()
    }
}
