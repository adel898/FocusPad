import Foundation

/// نوع جلسة/مهمة المذاكرة
public enum StudyKind: String, CaseIterable, Codable, Identifiable {
    case theory, lab, problems, revision, reading, exam

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .theory:    return "Theory"
        case .lab:       return "Lab"
        case .problems:  return "Problems"
        case .revision:  return "Revision"
        case .reading:   return "Reading"
        case .exam:      return "Exam"
        }
    }

    public var shortTag: String {
        switch self {
        case .theory:    return "TH"
        case .lab:       return "LB"
        case .problems:  return "PR"
        case .revision:  return "RV"
        case .reading:   return "RD"
        case .exam:      return "EX"
        }
    }
}
