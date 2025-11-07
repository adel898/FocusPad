// Core/Workspace/ExternalWorkspaceManager.swift
import Foundation
import UIKit

/// يفتح Notability بأبسط طريقة ممكنة على حساب Apple مجاني.
/// الأولوية: Shortcut (لو متاح) → رابط Notability مباشر → فتح التطبيق فقط.
@MainActor
enum ExternalWorkspaceManager {

    /// جرّب تشغيل Shortcut باسم معيّن.
    private static func tryRunShortcut(named name: String, extraQueryItems: [URLQueryItem] = []) {
        // ملاحظة: اسم الشورتكات لازم يطابق الموجود في تطبيق Shortcuts
        var comps = URLComponents()
        comps.scheme = "shortcuts"
        comps.host = "run-shortcut"
        comps.queryItems = [URLQueryItem(name: "name", value: name)] + extraQueryItems
        if let url = comps.url {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }

    /// جرّب فتح روابط متعددة بالتتابع (أول واحدة تنجح).
    private static func openFirstAvailable(_ urls: [URL]) {
        guard !urls.isEmpty else { return }
        // بدون canOpenURL لتجنب الحاجة لإضافة LSApplicationQueriesSchemes حالياً
        for url in urls {
            UIApplication.shared.open(url, options: [:], completionHandler: { _ in })
            // نرسل كل الروابط؛ النظام سيتجاهل غير المدعوم. هذا أبسط حل الآن.
        }
    }

    /// يفتح Notability ويضع عنوان المذكرة في الحافظة (لو وُفر).
    static func openNotability(noteTitleClipboard: String? = nil) {
        if let title = noteTitleClipboard, !title.isEmpty {
            ClipboardHelper.setString(title)
        }

        // 1) جرّب Shortcut مخصّص لو عندك (اختياري):
        //    - "Open Note from Clipboard" : يقرأ العنوان من الحافظة ويفتح/ينشئ الملاحظة.
        //    - "Open Notability"          : يفتح التطبيق فقط.
        // مفيش مشكلة لو الشورتكات مش موجودة؛ هنكمل للخطوة التالية.
        tryRunShortcut(named: "Open Note from Clipboard")
        tryRunShortcut(named: "Open Notability")

        // 2) جرّب روابط Notability الشائعة
        // ملاحظة: مخطط notability:// غير موثق رسميًا وقد يختلف بين الإصدارات.
        var candidates: [URL] = []
        if let u1 = URL(string: "notability://") { candidates.append(u1) }
        if let u2 = URL(string: "notability:") { candidates.append(u2) }

        // 3) افتح أول رابط متاح (أو يتجاهل النظام غير المدعوم)
        openFirstAvailable(candidates)
    }
}
