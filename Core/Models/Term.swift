import Foundation
import SwiftData

@Model
final class Term {
    @Attribute(.unique) var label: String
    var startDate: Date
    var endDate: Date
    var createdAt: Date
    var updatedAt: Date

    init(label: String, startDate: Date, endDate: Date) {
        self.label = label
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = .now
        self.updatedAt = .now
    }

    var isActive: Bool {
        let now = Date()
        return now >= startDate && now <= endDate
    }
}
