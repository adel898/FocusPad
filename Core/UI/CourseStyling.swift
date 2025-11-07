import SwiftUI

enum CourseStyling {
    static func color(for code: String?) -> Color {
        guard let c = code?.uppercased() else { return .accentColor }
        switch true {
        case c.hasPrefix("CSC"): return .blue
        case c.hasPrefix("INT"): return .purple
        case c.hasPrefix("CVL221"): return .teal
        case c.hasPrefix("CVL281"): return .green
        case c.hasPrefix("CVL282"): return .orange
        case c.hasPrefix("MTH"): return .pink
        default: return .accentColor
        }
    }

    static func icon(for code: String?) -> String {
        guard let c = code?.uppercased() else { return "target" }
        switch true {
        case c.hasPrefix("CSC"): return "desktopcomputer"
        case c.hasPrefix("INT"): return "book.closed"
        case c.hasPrefix("CVL221"): return "cube.box"
        case c.hasPrefix("CVL281"): return "level"
        case c.hasPrefix("CVL282"): return "square.grid.3x3"
        case c.hasPrefix("MTH"): return "function"
        default: return "target"
        }
    }

    static func isWarmup(title: String) -> Bool {
        title.lowercased().hasPrefix("warm-up")
    }

    static func parseCourse(from title: String) -> String? {
        // صيغة مثل: "CSC111 — conversion-drills" أو "Warm-up — CSC111 ..."
        if isWarmup(title: title) {
            // حاول استخراج الكود بعد الشرطة الطويلة
            if let rng = title.range(of: "—") {
                let rest = title[rng.upperBound...].trimmingCharacters(in: .whitespaces)
                return rest.split(separator: " ").first.map { String($0).uppercased() }
            }
            return nil
        } else {
            return title.split(separator: "—", maxSplits: 1).first.map { String($0).trimmingCharacters(in: .whitespaces).uppercased() }
        }
    }
}
